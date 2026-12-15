<%--
    Document   : clothes_pickup
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Book a clothes pickup | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/donor_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Book a clothes pickup</h1>
            <p>Choose when a volunteer can come by. Keep the clothes packed in a bag or box by the door.</p>
        </div>

        <form class="panel narrow" action="Pickup_clothes" method="POST">
                <%= csrfInput(session) %>
            <div class="form-grid">
                <div class="field">
                    <label for="txt_name">Your name <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_name" name="txt_name" maxlength="50" placeholder="e.g. Sunita Patil" autocomplete="name" required>
                </div>
                <div class="field half">
                    <label for="txt_date">Pickup date <span class="req" aria-hidden="true">*</span></label>
                    <input type="date" id="txt_date" name="txt_date" min="<%= today() %>" required>
                </div>
                <div class="field half">
                    <label for="txt_time">Pickup time <span class="req" aria-hidden="true">*</span></label>
                    <input type="time" id="txt_time" name="txt_time" required>
                    <p class="help">Volunteers collect between 9 am and 6 pm.</p>
                </div>
                <div class="field">
                    <label for="txt_address">Pickup address <span class="req" aria-hidden="true">*</span></label>
                    <textarea id="txt_address" name="txt_address" maxlength="100" rows="3" placeholder="House no. and street near a landmark" autocomplete="street-address" required></textarea>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" name="btn_save" value="Donate">Book pickup</button>
                </div>
            </div>
        </form>
    </main>
</div>
</body>
</html>
