package com.ledger.servlet;

import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/scan-receipt")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB
    maxFileSize = 5 * 1024 * 1024,        // 5 MB max image
    maxRequestSize = 6 * 1024 * 1024      // 6 MB max request
)
public class ScanReceiptServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String GEMINI_URL =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"error\":\"Session expired. Please sign in again.\"}");
            return;
        }

        String apiKey = System.getenv("GEMINI_API_KEY");
        if (apiKey == null || apiKey.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\":\"GEMINI_API_KEY is not configured in server environment.\"}");
            return;
        }

        Part filePart = request.getPart("receipt");
        if (filePart == null || filePart.getSize() == 0) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"No image file uploaded.\"}");
            return;
        }

        String mimeType = filePart.getContentType();
        if (mimeType == null || !mimeType.startsWith("image/")) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"Please upload a valid image (JPG, PNG, or WebP).\"}");
            return;
        }

        byte[] imageBytes;
        try (InputStream is = filePart.getInputStream()) {
            imageBytes = is.readAllBytes();
        }
        String base64Image = Base64.getEncoder().encodeToString(imageBytes);

        String prompt = "Extract expense details from this receipt or UPI payment screenshot. "
                + "Return ONLY a valid raw JSON object with no markdown fences and no extra text. "
                + "Use exactly these keys: "
                + "{\"title\": string or null, "
                + "\"amount\": plain decimal number with NO currency symbol or commas (for example 869.5 or 640.00) or null, "
                + "\"date\": \"YYYY-MM-DD\" or null, "
                + "\"category\": one of \"Food\",\"Travel\",\"Stay\",\"Shopping\",\"Utilities\",\"Other\" or \"Other\", "
                + "\"paidBy\": string or null}. "
                + "Always extract the main payment/total amount. "
                + "If the payer name is not clearly shown on the receipt, set paidBy to null.";

        String requestBody = "{"
                + "\"contents\":[{\"parts\":["
                + "{\"text\":\"" + escapeJson(prompt) + "\"},"
                + "{\"inline_data\":{\"mime_type\":\"" + escapeJson(mimeType) + "\",\"data\":\"" + base64Image + "\"}}"
                + "]}],"
                + "\"generationConfig\":{\"temperature\":0.1}"
                + "}";

        try {
            HttpClient client = HttpClient.newHttpClient();
            HttpRequest httpRequest = HttpRequest.newBuilder()
                    .uri(URI.create(GEMINI_URL + apiKey.trim()))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(requestBody, StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> apiResponse = client.send(httpRequest, HttpResponse.BodyHandlers.ofString());

            if (apiResponse.statusCode() != 200) {
                System.out.println("Gemini API Error (" + apiResponse.statusCode() + "): " + apiResponse.body());
                response.setStatus(HttpServletResponse.SC_BAD_GATEWAY);
                response.getWriter().write("{\"error\":\"Gemini API error (" + apiResponse.statusCode() + "). Check Eclipse console for details.\"}");
                return;
            }

            String extractedJson = extractModelTextAsJson(apiResponse.body());
            System.out.println("Gemini Extracted JSON: " + extractedJson);

            if (extractedJson == null) {
                response.setStatus(422);
                response.getWriter().write("{\"error\":\"Could not read receipt details from this image. Try a clearer photo.\"}");
                return;
            }

            response.getWriter().write(extractedJson);
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\":\"Server error while scanning receipt.\"}");
        }
    }

    private String extractModelTextAsJson(String apiBody) {
        Pattern p = Pattern.compile("\"text\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"");
        Matcher m = p.matcher(apiBody);
        if (!m.find()) {
            return null;
        }
        String text = m.group(1)
                .replace("\\n", "\n")
                .replace("\\r", "\r")
                .replace("\\\"", "\"")
                .replace("\\\\", "\\")
                .trim();

        // Strip ```json ... ``` fences if Gemini includes them
        text = text.replaceAll("(?s)^```json\\s*", "")
                   .replaceAll("(?s)^```\\s*", "")
                   .replaceAll("(?s)\\s*```$", "")
                   .trim();

        int start = text.indexOf('{');
        int end = text.lastIndexOf('}');
        if (start == -1 || end == -1 || end <= start) {
            return null;
        }
        return text.substring(start, end + 1);
    }

    private String escapeJson(String s) {
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}