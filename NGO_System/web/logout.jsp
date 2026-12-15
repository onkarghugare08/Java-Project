<%--
    Document   : logout
    Ends the session and returns to the home page.
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    session.invalidate();
    response.sendRedirect("index.html");
%>
