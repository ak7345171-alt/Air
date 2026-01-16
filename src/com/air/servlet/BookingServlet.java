package com.air.servlet;

import com.air.util.DBConnect;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import javax.servlet.RequestDispatcher;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/BookServlet")
public class BookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        String name = request.getParameter("name");
        String airlinesIdStr = request.getParameter("airlines_id");
        String seatsStr = request.getParameter("seats");

        if (name == null || name.trim().isEmpty() || airlinesIdStr == null || seatsStr == null) {
            writeError(response, "Invalid input. Please fill the form correctly.");
            return;
        }

        int airlinesId, seatsReq;
        try {
          airlinesId = Integer.parseInt(airlinesIdStr);
            seatsReq = Integer.parseInt(seatsStr);
            if (seatsReq < 1) {
                writeError(response, "Seats must be ≥ 1.");
                return;
            }
        } catch (NumberFormatException nfe) {
            writeError(response, "Seats/Airline selection is invalid.");
            return;
        }

        Connection con = null;
        PreparedStatement psSel = null, psIns = null, psUpd = null;
        ResultSet rs = null;

        try {
            con = DBConnect.getConnection();
            if (con == null) {
                writeError(response, "DB connection is null. Check DB credentials / driver JAR.");
                return;
            }

            con.setAutoCommit(false); // Transaction start

            // Lock row to avoid race
            psSel = con.prepareStatement(
                "SELECT price, seats FROM airlines WHERE airlines_id=? FOR UPDATE");
            psSel.setInt(1, airlinesId);
            rs = psSel.executeQuery();

            if (!rs.next()) {
                con.rollback();
                writeError(response, "Selected airlines not found.");
                return;
            }

            double price = rs.getDouble("price");
            int available = rs.getInt("seats");

            if (seatsReq > available) {
                con.rollback();
                writeError(response, "Not enough seats available. Available: " + available);
                return;
            }

            double total = seatsReq * price;

            // Insert booking

            psIns = con.prepareStatement(
                "INSERT INTO bookings(airlines_id, customer_name, seats_booked, total_amount) VALUES (?,?,?,?)");
            psIns.setInt(1, airlinesId);
            psIns.setString(2, name.trim());
            psIns.setInt(3, seatsReq);
            psIns.setDouble(4, total);
            psIns.executeUpdate();

            // Reduce seats
            psUpd = con.prepareStatement("UPDATE airlines SET seats = seats - ? WHERE airlines_id = ?");
            psUpd.setInt(1, seatsReq);
            psUpd.setInt(2, airlinesId);
            psUpd.executeUpdate();

            con.commit();

request.setAttribute("total", total);

            RequestDispatcher rd = request.getRequestDispatcher("success.jsp");

            rd.forward(request, response);

        } catch (Exception ex) {
            if (con != null) try { con.rollback(); } catch (Exception ignore) {}
            ex.printStackTrace();
            writeError(response, "Error during booking: " + ex.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignore) {}
            try { if (psSel != null) psSel.close(); } catch (Exception ignore) {}
            try { if (psIns != null) psIns.close(); } catch (Exception ignore) {}
            try { if (psUpd != null) psUpd.close(); } catch (Exception ignore) {}
            try { if (con != null) con.setAutoCommit(true); } catch (Exception ignore) {}
        }
    }


    private void writeError(HttpServletResponse response, String msg) throws IOException {
        PrintWriter out = response.getWriter();
        out.println("<!DOCTYPE html><html><head><title>Error</title></head><body>");
        out.println("<h3 style='color:red'>" + msg + "</h3>");
        out.println("<p><a href='register.jsp'>&laquo; Back to Booking</a>|<a href='login.jsp'>&laquo; Back to Booking</a>|<a href='booking.jsp'>&laquo; Back to Booking</a> | <a href='index.jsp'>Home</a>|<a href='register.jsp'>Home</a>|<a href='login.jsp'>Home</a></p>");
        out.println("</body></html>");

}
}


