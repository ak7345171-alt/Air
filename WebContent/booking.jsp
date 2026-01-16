<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" %>
<%
    request.setCharacterEncoding("UTF-8");
    String url = "jdbc:mysql://localhost:3306/airlines?useSSL=false&serverTimezone=UTC";
    String user = "root";          // <-- change
    String pass = "123456";  // <-- change

    String airlinesIdParam = request.getParameter("airlines_id");
    Integer selairlinesId = null;
    try { if (airlinesIdParam != null) selairlinesId = Integer.valueOf(airlinesIdParam); } catch(Exception ignored){}
%>
<!DOCTYPE html>
<html>
<head>
    <title>Book  Your Airline Ticket</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 24px; }
        .card { max-width: 560px; border:1px solid #ddd; padding:20px; border-radius:8px; }
        label { display:block; margin-top:12px; }
        input[type="text"], input[type="number"], select { width:100%; padding:8px; margin-top:6px; }
        .btn { margin-top:16px; padding:10px 16px; border:0; background:#0b74de; color:#fff; border-radius:4px; cursor:pointer; }
        a { text-decoration:none; color:#0b74de; }
        .muted { color:#666; font-size: 13px; }
    </style>
    <script>
        function validateForm() {
            const name = document.getElementById('name').value.trim();
            const seats = parseInt(document.getElementById('seats').value, 10);
            if (!name) { alert("Please enter your name."); return false; }
            if (!seats || seats < 1) { alert("Please enter seats (>=1)."); return false; }
            return true;
        }
    </script>
</head>
<body>
<a href="register.jsp">&laquo; Back to Registration</a>
    <a href="login.jsp">&laquo; Back to login</a>
    
    <a href="index.jsp">&laquo; Back to Home</a>
    
<h2>Book Your Airline Ticket</h2>

    <div class="card">
        <form action="BookServlet" method="post" onsubmit="return validateForm();">
            <label for="name">Passenger Name</label>
            <input type="text" id="name" name="name" required>
            <label for="airlines_id">Select Flight</label>
            <select id="airlines_id" name="airlines_id" required>
                <%
                    Connection con = null; PreparedStatement ps = null; ResultSet rs = null;
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        con = DriverManager.getConnection(url, user, pass);
                        ps = con.prepareStatement("SELECT airlines_id, airlines_name, source, destination, seats, price FROM airlines ORDER BY airlines_id");
                        rs = ps.executeQuery();
                        while (rs.next()) {
                            int bid = rs.getInt("airlines_id");
                            String bname = rs.getString("airlines_name");
                            String src = rs.getString("source");
                            String dst = rs.getString("destination");
                            int seatsAvail = rs.getInt("seats");
                            double price = rs.getDouble("price");
                            boolean disabled = seatsAvail <= 0;
                %>
                    <option value="<%= bid %>"
                        <%= (selairlinesId!=null && selairlinesId==bid ? "selected" : "") %>
                        <%= (disabled ? "disabled" : "") %>>
                        <%= bname %> (<%= src %> → <%= dst %>) | Seats: <%= seatsAvail %> | ₹<%= String.format("%.2f", price) %>/seat
                    </option>
                <%
                        }
                    } catch (Exception e) {
                %>
                    </select>
                    <p style="color:red;">Error loading  Airline list: <%= e.getMessage() %></p>
                <%
                    } finally {
                        try { if (rs!=null) rs.close(); } catch(Exception ig){}
                        try { if (ps!=null) ps.close(); } catch(Exception ig){}
                        try { if (con!=null) con.close(); } catch(Exception ig){}
                    }
                %>

            <label for="seats">Number of Seats</label>
            <input type="number" id="seats" name="seats" min="1" required>

            <button type="submit" class="btn">Book Your Flight Ticket</button>
        </form>
        <p class="muted">Note: Availability is checked again on the server at the time of booking.</p>
    <body style="background-image: url('images/airplaneseats.jpg'); background-size: cover;">
    
    </div>
    
</body>
</html>

