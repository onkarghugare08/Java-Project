<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <%@include file="/WEB-INF/jspf/head.jspf" %>
    <title>Contact | Save Poor</title>
</head>
<body>
<a class="skip-link" href="#main">Skip to content</a>
<header class="site-header">
    <div class="toran" aria-hidden="true"></div>
    <div class="wrap bar">
        <a class="brand" href="index.html"><img src="assets/images/logo.png" alt=""> Save Poor</a>
        <nav class="site-nav" aria-label="Main">
            <a href="index.html">Home</a>
            <a href="about.html">About</a>
            <a href="contact.jsp" aria-current="page">Contact</a>
            <a href="User_login.jsp">Sign in</a>
            <a class="btn btn-primary" href="User_registration.jsp">Start donating</a>
        </nav>
    </div>
</header>

<main id="main">
    <%@include file="/WEB-INF/jspf/flash.jspf" %>
    <section class="page-intro">
        <div class="wrap">
            <h1>Contact us</h1>
            <p>Questions about a pickup, a large donation, or volunteering? Send a message and the team will read it.</p>
        </div>
    </section>

    <section class="band" style="padding-top:1rem">
        <div class="wrap split">
            <form class="panel" action="Feedback_user" method="POST">
                <%= csrfInput(session) %>
                <input type="hidden" name="return" value="contact">
                <div class="form-grid">
                    <div class="field half">
                        <label for="txt_name">Your name <span class="req" aria-hidden="true">*</span></label>
                        <input type="text" id="txt_name" name="txt_name" maxlength="50" autocomplete="name" required>
                    </div>
                    <div class="field half">
                        <label for="txt_email">Email <span class="req" aria-hidden="true">*</span></label>
                        <input type="email" id="txt_email" name="txt_email" maxlength="50" autocomplete="email" required>
                    </div>
                    <div class="field">
                        <label for="txt_mes">Message <span class="req" aria-hidden="true">*</span></label>
                        <textarea id="txt_mes" name="txt_mes" maxlength="500" rows="6" required></textarea>
                    </div>
                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary" name="btn_save" value="Submit">Send message</button>
                    </div>
                </div>
            </form>

            <div class="visit" style="grid-template-columns:1fr">
                <div>
                    <h3>Visit</h3>
                    <address>24, Gandhi Nagar, near Big Bazaar<br>Gadhinglaj, Kolhapur</address>
                </div>
                <div>
                    <h3>Call</h3>
                    <p><a href="tel:+917218438735">+91 72184 38735</a><br>Monday to Saturday, 9 am to 6 pm</p>
                </div>
                <div>
                    <h3>Email</h3>
                    <p><a href="mailto:ngo12@gmail.com">ngo12@gmail.com</a><br><a href="mailto:Trust15@gmail.com">Trust15@gmail.com</a></p>
                </div>
            </div>
        </div>
    </section>
</main>

<footer class="site-footer">
    <div class="wrap">
        <p>&copy; 2026 Save Poor, Gadhinglaj. Designed by Onkar.</p>
        <p><a href="login.jsp">Staff sign in</a></p>
    </div>
</footer>
</body>
</html>
