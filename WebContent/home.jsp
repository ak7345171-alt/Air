<center>

<%
    String userName = (String) session.getAttribute("userName");
    if (userName == null) {
        response.sendRedirect("login.jsp");
    }
%>


<h2>Welcome, <%=userName  %>!</h2>
<a href="index.jsp">Choose a Flight</a>


</center>
    <img alt="" src="images/pngfind.com-ww2-plane-png-5368209.png">
