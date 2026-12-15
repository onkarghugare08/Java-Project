<%--
    Document   : notification
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Send a thank-you note | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/donor_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Send a thank-you note</h1>
            <p>Received help from Save Poor? Your organisation can leave a note for the volunteers who made it happen.</p>
        </div>

        <form class="panel narrow" action="Notification" method="POST">
                <%= csrfInput(session) %>
            <div class="form-grid">
                <div class="field third">
                    <label for="txt_num">Registration number <span class="req" aria-hidden="true">*</span></label>
                    <input type="number" id="txt_num" name="txt_num" placeholder="e.g. 1042" onkeypress="return isNumber(event)" required>
                </div>
                <div class="field two-thirds">
                    <label for="txt_name">Organisation name</label>
                    <input type="text" id="txt_name" name="txt_name" maxlength="50" placeholder="e.g. Snehalaya Childrens Home" autocomplete="organization">
                </div>
                <div class="field">
                    <label for="txt_msg">Your message</label>
                    <textarea id="txt_msg" name="txt_msg" maxlength="100" rows="4" placeholder="What did the donation make possible"></textarea>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" name="btn_save" value="Submit">Send note</button>
                </div>
            </div>
        </form>
    </main>
</div>
</body>
</html>
