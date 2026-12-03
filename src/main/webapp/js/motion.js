document.addEventListener("DOMContentLoaded", () => {
    if (typeof gsap === "undefined") return;

    // 1. Navbar subtle drop-in
    gsap.from(".navbar", {
        y: -24,
        opacity: 0,
        duration: 0.6,
        ease: "power3.out"
    });

    // 2. Auth Glass Card or Hero Section entrance
    gsap.from(".glass-card, .hero-section", {
        y: 22,
        opacity: 0,
        duration: 0.7,
        ease: "power3.out",
        clearProps: "transform"
    });

    // 3. Staggered reveal for Dashboard Group Cards, Feature Cards, & Expense Rows
    const staggerTargets = document.querySelectorAll(".group-card, .expense-item, .feature-card");
    if (staggerTargets.length > 0) {
        gsap.from(staggerTargets, {
            y: 24,
            opacity: 0,
            duration: 0.55,
            stagger: 0.08,
            ease: "power2.out",
            clearProps: "transform"
        });
    }

    // 4. Tactile spring press micro-interaction on buttons
    document.querySelectorAll("button, .btn, .btn-primary, .btn-secondary, .btn-sm").forEach((btn) => {
        btn.addEventListener("mousedown", () => {
            gsap.to(btn, { scale: 0.97, duration: 0.12, ease: "power2.out" });
        });
        btn.addEventListener("mouseup", () => {
            gsap.to(btn, { scale: 1, duration: 0.25, ease: "elastic.out(1, 0.5)" });
        });
        btn.addEventListener("mouseleave", () => {
            gsap.to(btn, { scale: 1, duration: 0.2, ease: "power2.out" });
        });
    });

    // 5. Glassy navbar scroll intensification
    const navbar = document.querySelector(".navbar");
    if (navbar) {
        window.addEventListener("scroll", () => {
            if (window.scrollY > 20) {
                navbar.style.background = "rgba(8, 8, 8, 0.88)";
                navbar.style.borderBottomColor = "rgba(212, 21, 20, 0.35)";
            } else {
                navbar.style.background = "rgba(8, 8, 8, 0.65)";
                navbar.style.borderBottomColor = "rgba(205, 203, 202, 0.12)";
            }
        }, { passive: true });
    }
});

// Apply saved theme immediately on load
(function () {
    const saved = localStorage.getItem('el-theme') || 'dark';
    document.documentElement.setAttribute('data-theme', saved);
})();

document.addEventListener('DOMContentLoaded', () => {
    const btn = document.getElementById('themeToggleBtn');
    if (!btn) return;

    btn.addEventListener('click', (e) => {
        const current = document.documentElement.getAttribute('data-theme') || 'dark';
        const next = current === 'dark' ? 'light' : 'dark';

        const applyTheme = () => {
            document.documentElement.setAttribute('data-theme', next);
            localStorage.setItem('el-theme', next);
        };

        // Fallback if browser doesn't support View Transitions API
        if (!document.startViewTransition) {
            applyTheme();
            return;
        }

        const x = e.clientX;
        const y = e.clientY;
        const endRadius = Math.hypot(
            Math.max(x, window.innerWidth - x),
            Math.max(y, window.innerHeight - y)
        );

        const transition = document.startViewTransition(() => {
            applyTheme();
        });

        transition.ready.then(() => {
            document.documentElement.animate(
                {
                    clipPath: [
                        `circle(0px at ${x}px ${y}px)`,
                        `circle(${endRadius}px at ${x}px ${y}px)`
                    ]
                },
                {
                    duration: 520,
                    easing: 'cubic-bezier(0.22, 1, 0.36, 1)',
                    pseudoElement: '::view-transition-new(root)'
                }
            );
        });
    });
});