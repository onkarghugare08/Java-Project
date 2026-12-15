<%--
    Document   : error
    Shown for missing pages (404) and server errors (500). Never shows technical details.
--%>
<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<%
    Object code = request.getAttribute("javax.servlet.error.status_code");
    boolean missing = code != null && "404".equals(code.toString());
    if (exception != null) {
        application.log("Unhandled error", exception);
    }
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="icon" href="assets/images/logo.png">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,600..800&family=Hind:wght@400;500;600&display=swap">
    <link rel="stylesheet" href="assets/css/savepoor.css">
    <title><%= missing ? "Page not found" : "Something went wrong" %> | Save Poor</title>
</head>
<body>
<header class="site-header">
    <div class="toran" aria-hidden="true"></div>
    <div class="wrap bar">
        <a class="brand" href="index.html"><img src="assets/images/logo.png" alt=""> Save Poor</a>
    </div>
</header>
<main id="main" class="page-intro">
    <div class="wrap">
        <% if (missing) { %>
            <h1>That page isn&rsquo;t here</h1>
            <p>The link may be old or mistyped. Start again from the home page.</p>
        <% } else { %>
            <h1>Something went wrong</h1>
            <p>The problem is on our side. Try again in a minute, or call +91 72184 38735 if it keeps happening.</p>
        <% } %>
        <p><a class="btn btn-primary" href="index.html">Go to the home page</a></p>
    </div>
</main>
</body>
</html>
