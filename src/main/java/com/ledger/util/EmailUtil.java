package com.ledger.util;

import java.util.Properties;
import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import jakarta.mail.internet.MimeBodyPart;
import jakarta.mail.internet.MimeMultipart;

public class EmailUtil {

    // Replace locally with your Gmail & 16-char App Password (DO NOT push real credentials to GitHub)
	private static final String SENDER_EMAIL = System.getenv("LEDGER_EMAIL");
	private static final String APP_PASSWORD = System.getenv("LEDGER_APP_PASSWORD");
	
    public static void sendOtpEmail(String recipientEmail, String recipientName, String otp)
            throws MessagingException {

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, APP_PASSWORD);
            }
        });

        Message message = new MimeMessage(session);
        try {
            message.setFrom(new InternetAddress(SENDER_EMAIL, "ExpenseLedger"));
        } catch (java.io.UnsupportedEncodingException e) {
            message.setFrom(new InternetAddress(SENDER_EMAIL));
        }

        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipientEmail));
        message.setSubject("ExpenseLedger - Verify your email address");

        String plainText = String.format(
            "Hi %s,\n\nYour ExpenseLedger verification code is: %s\n\nThis code expires in 5 minutes.\nIf you did not request this, you can safely ignore this email.",
            recipientName, otp
        );

        String htmlBody = """
                <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 480px; margin: 0 auto; padding: 24px; background: #0f0f11; color: #f4f4f5; border-radius: 12px; border: 1px solid #27272a;">
                    <h2 style="margin: 0 0 8px; color: #ffffff;">Expense<span style="color: #D41514;">Ledger</span></h2>
                    <p style="color: #a1a1aa; font-size: 14px;">Hi %s,</p>
                    <p style="color: #e4e4e7; font-size: 14px;">Use the verification code below to finish creating your account. This code expires in <strong>5 minutes</strong>.</p>
                    <div style="margin: 20px 0; padding: 14px; text-align: center; background: #18181b; border: 1px solid #D41514; border-radius: 8px; font-size: 28px; font-weight: 800; letter-spacing: 6px; color: #ffffff;">
                        %s
                    </div>
                    <p style="color: #71717a; font-size: 12px;">If you did not request this code, you can safely ignore this email.</p>
                </div>
                """.formatted(recipientName, otp);

        MimeBodyPart textPart = new MimeBodyPart();
        textPart.setText(plainText, "UTF-8");

        MimeBodyPart htmlPart = new MimeBodyPart();
        htmlPart.setContent(htmlBody, "text/html; charset=UTF-8");

        MimeMultipart multipart = new MimeMultipart("alternative");
        multipart.addBodyPart(textPart);
        multipart.addBodyPart(htmlPart);

        message.setContent(multipart);
        Transport.send(message);
    }
}