<%--
    Document   : User_payment
    Money donations. The form records a pledge (Payment_Page servlet); this page then
    shows a link that opens the donor's UPI app to pay the NGO's UPI ID (web.xml: ngo.upiId).
    Author     : Onkar
--%>
<%@page import="java.net.URLEncoder"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="ngo.Auth"%>
<%@page import="ngo.Db"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private static String upiEncode(String s) throws java.io.UnsupportedEncodingException {
        return URLEncoder.encode(s, "UTF-8").replace("+", "%20");
    }
%>
<%
    String ngoUpi = application.getInitParameter("ngo.upiId");
    ngoUpi = ngoUpi == null ? "" : ngoUpi.trim();
    // Demo mode (web.xml: ngo.paymentDemo) only applies while no real UPI ID is set.
    boolean payDemo = ngoUpi.isEmpty() && "true".equalsIgnoreCase(application.getInitParameter("ngo.paymentDemo"));

    // After a pledge, load it (only if it belongs to this donor).
    String pledgeId = request.getParameter("pledge");
    Integer pledgeAmount = null;
    if (pledgeId != null && pledgeId.matches("\\d{1,18}")) {
        try (Connection cn = Db.open(application);
             PreparedStatement ps = Db.prepare(cn, "select amount from payment where s_id=? and contact=?",
                     Long.valueOf(pledgeId), Auth.donorContact(session));
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                pledgeAmount = rs.getInt("amount");
            }
        } catch (Exception ex) {
            application.log("Could not load pledge " + pledgeId, ex);
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Give money by UPI | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/donor_sidebar.jspf" %>
    <main class="app-main" id="main">
<% if (payDemo) { %>
        <p class="demo-banner" role="note"><strong>Demo site:</strong> no real money is taken. Payments here are simulated.</p>
<% } %>
<% if (pledgeAmount != null) { %>
        <div class="page-head">
            <h1>Finish your gift</h1>
            <p>Thank you. Complete the payment in your UPI app; staff will mark it received once it reaches our account.</p>
        </div>
        <div class="panel narrow pay-box">
            <p class="amount">&#8377;<%= pledgeAmount %></p>
    <% if (!ngoUpi.isEmpty()) {
           String link = "upi://pay?pa=" + upiEncode(ngoUpi) + "&pn=" + upiEncode("Save Poor")
                   + "&am=" + pledgeAmount + "&cu=INR&tn=" + upiEncode("Donation " + pledgeId);
    %>
            <a class="btn btn-primary" href="<%= esc(link) %>">Open my UPI app</a>
            <p class="help">On a computer? Pay from any UPI app on your phone to <span class="upi-id"><%= esc(ngoUpi) %></span> and add &ldquo;Donation <%= esc(pledgeId) %>&rdquo; as the note.</p>
    <% } else if (payDemo) { %>
            <div data-demo-pay>
                <button type="button" class="btn btn-primary" data-demo-pay-button>Open my UPI app</button>
                <p class="help">On the live site, this opens the donor&rsquo;s UPI app (Google Pay, PhonePe, Paytm) with the amount filled in.</p>
            </div>
            <p class="demo-done" role="status" hidden><strong>Payment simulated.</strong> Gift <%= esc(pledgeId) %> is now waiting for staff to confirm it on the UPI gifts page.</p>
    <% } else { %>
            <p>Online payment isn&rsquo;t switched on yet. We&rsquo;ve saved your pledge, and the team will call you about how to pay.</p>
    <% } %>
            <a class="btn btn-quiet btn-sm" href="User_payment.jsp">Give a different amount</a>
        </div>
<% } else { %>
        <div class="page-head">
            <h1>Give money by UPI</h1>
            <p>Money helps us buy rice, dal and oil when donations run short, and pay for fuel for pickups.</p>
        </div>

        <form class="panel narrow" action="Payment_Page" method="POST">
            <%= csrfInput(session) %>
            <div class="form-grid">
                <div class="field half">
                    <label for="amount">Amount in rupees <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="amount" name="amount" inputmode="numeric" pattern="[0-9]{1,6}" maxlength="6" placeholder="e.g. 500" onkeypress="return isNumber(event)" required>
                </div>
                <div class="field half">
                    <label for="txt_upi_id">Your UPI ID</label>
                    <input type="text" id="txt_upi_id" name="txt_upi_id" maxlength="100" placeholder="name@bank" autocomplete="off">
                    <p class="help">Optional. Helps us match your payment.</p>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" name="txt_submit" value="Pay">Continue to pay</button>
                </div>
            </div>
        </form>
<% } %>
    </main>
</div>
</body>
</html>
