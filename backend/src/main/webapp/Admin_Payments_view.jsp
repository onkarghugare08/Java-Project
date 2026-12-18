<%--
    Document   : Admin_Payments_view
    Author     : Onkar
--%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="ngo.Auth"%>
<%@page import="ngo.Db"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>UPI gifts | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/admin_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>UPI gifts</h1>
            <p>Money donors said they sent. Check each one against the bank statement, then mark it received.</p>
        </div>

        <div class="table-wrap">
        <table class="data-table">
          <thead>
          <tr>
            <th scope="col">No.</th>
            <th scope="col">Donor</th>
            <th scope="col">Phone</th>
            <th scope="col">Their UPI ID</th>
            <th scope="col">Amount</th>
            <th scope="col">Pledged on</th>
            <th scope="col">Status</th>
            <th scope="col"><span class="visually-hidden">Actions</span></th>
          </tr>
          </thead>
          <tbody>
<%
    int rows = 0;
    String loadError = null;
    try (Connection cn = Db.open(application);
         PreparedStatement ps = cn.prepareStatement("select * from payment order by status='pledged' desc, s_id desc")) {
        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                rows++;
                String rowId = rs.getString("s_id");
                String formId = "row-" + esc(rowId);
%>
          <tr>
            <td class="cell-id"><%= esc(rowId) %></td>
            <td class="cell-text"><%= esc(rs.getString("name")) %></td>
            <td><a href="tel:<%= esc(rs.getString("contact")) %>"><%= esc(rs.getString("contact")) %></a></td>
            <td class="cell-text"><%= esc(rs.getString("upi_id")) %></td>
            <td>&#8377;<%= esc(rs.getString("amount")) %></td>
            <td class="cell-text"><%= esc(rs.getString("created_at")) %></td>
            <td>
                <% String statusVal = rs.getString("status"); %>
                <select class="cell-input status status-<%= esc(statusVal) %>" form="<%= formId %>" name="txt_status" aria-label="Status, row <%= esc(rowId) %>">
                <% for (String opt : new String[] {"pledged", "received", "cancelled"}) { %>
                    <option value="<%= opt %>"<%= opt.equals(statusVal) ? " selected" : "" %>><%= opt %></option>
                <% } %>
                </select>
            </td>
            <td class="row-actions">
                <form id="<%= formId %>" action="Payment_Page" method="POST">
                    <%= csrfInput(session) %>
                    <input type="hidden" name="txt_id" value="<%= esc(rowId) %>">
                    <button type="submit" class="btn btn-sm btn-quiet" name="btn_save" value="Update">Save</button>
                    <button type="submit" class="btn btn-sm btn-danger" name="btn_save" value="Delete" data-confirm="Delete this payment record? This can&#39;t be undone.">Delete</button>
                </form>
            </td>
          </tr>
<%
            }
        }
    } catch (Exception ex) {
        application.log("Could not load Admin_Payments_view", ex);
        loadError = String.valueOf(ex.getMessage());
    }
    if (loadError != null) {
%>
          <tr class="empty error">
            <td colspan="8">
                <p>This list couldn&rsquo;t be loaded. Check that PostgreSQL is running and that the ngo_system database exists (tables are created by the backend at startup).</p>
                <p class="help">Details: <%= esc(loadError) %></p>
            </td>
          </tr>
<%  } else if (rows == 0) { %>
          <tr class="empty">
            <td colspan="8">
                <p>No UPI gifts yet.</p>
            </td>
          </tr>
<%  } %>
          </tbody>
        </table>
        </div>
    <p class="table-note">Changes are saved one row at a time.</p>
    </main>
</div>
</body>
</html>
