<%--
    Document   : Admin_Feedback_view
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
    <title>Feedback | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/admin_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Feedback</h1>
            <p>Messages from the contact page and from donors.</p>
        </div>

        <div class="table-wrap">
        <table class="data-table">
          <thead>
          <tr>
            <th scope="col">No.</th>
            <th scope="col">Name</th>
            <th scope="col">Email</th>
            <th scope="col">Message</th>
            <th scope="col"><span class="visually-hidden">Actions</span></th>
          </tr>
          </thead>
          <tbody>
<%
    int rows = 0;
    String loadError = null;
    try (Connection cn = Db.open(application);
         PreparedStatement ps = cn.prepareStatement("select * from feedback order by s_id desc")) {
        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                rows++;
                String rowId = rs.getString("s_id");
                String formId = "row-" + esc(rowId);
%>
          <tr>
            <td class="cell-id"><%= esc(rowId) %></td>
            <td class="cell-text"><%= esc(rs.getString("fullname")) %></td>
            <td class="cell-text"><%= esc(rs.getString("email")) %></td>
            <td class="cell-text"><%= esc(rs.getString("feedback")) %></td>
            <td class="row-actions">
                <form id="<%= formId %>" action="Feedback_user" method="POST">
                    <%= csrfInput(session) %>
                    <input type="hidden" name="txt_id" value="<%= esc(rowId) %>">
                    <button type="submit" class="btn btn-sm btn-danger" name="btn_save" value="Delete" data-confirm="Delete this message? This can&#39;t be undone.">Delete</button>
                </form>
            </td>
          </tr>
<%
            }
        }
    } catch (Exception ex) {
        application.log("Could not load Admin_Feedback_view", ex);
        loadError = String.valueOf(ex.getMessage());
    }
    if (loadError != null) {
%>
          <tr class="empty error">
            <td colspan="5">
                <p>This list couldn&rsquo;t be loaded. Check that PostgreSQL is running and that the ngo_system database exists (tables are created by the backend at startup).</p>
                <p class="help">Details: <%= esc(loadError) %></p>
            </td>
          </tr>
<%  } else if (rows == 0) { %>
          <tr class="empty">
            <td colspan="5">
                <p>No messages yet.</p>
            </td>
          </tr>
<%  } %>
          </tbody>
        </table>
        </div>
    </main>
</div>
</body>
</html>
