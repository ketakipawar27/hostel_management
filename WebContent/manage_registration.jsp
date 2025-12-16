<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ include file="db.jsp" %>
<%
    int adminId = session.getAttribute("admin_id") != null ? (Integer) session.getAttribute("admin_id") : -1;
    if (adminId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }
    String msg = "";
    PreparedStatement ps = null;
    // Handle delete safely
    String deleteId = request.getParameter("delete");
    if (deleteId != null) {
        try {
            ps = con.prepareStatement("DELETE FROM payments WHERE registration_id=?");
            ps.setInt(1, Integer.parseInt(deleteId));
            ps.executeUpdate();
            ps.close();
            ps = con.prepareStatement("DELETE FROM registrations WHERE id=?");
            ps.setInt(1, Integer.parseInt(deleteId));
            int result = ps.executeUpdate();
            msg = result > 0 ? "Registration deleted successfully." : "Deletion failed.";
        } catch (Exception e) {
            msg = "Error deleting registration: " + e.getMessage();
        } finally {
            if (ps != null) ps.close();
        }
    }
    // Handle payment update
    String updateId = request.getParameter("update");
    String paymentAmountStr = request.getParameter("payment_amount");
    if (updateId != null && paymentAmountStr != null && !paymentAmountStr.isEmpty()) {
        try {
            double paymentAmount = Double.parseDouble(paymentAmountStr);
            // Check if 1 month has passed since registration
            ps = con.prepareStatement("SELECT date_registered FROM registrations WHERE id=?");
            ps.setInt(1, Integer.parseInt(updateId));
            ResultSet rsDate = ps.executeQuery();
            java.sql.Date regDate = null;
            if (rsDate.next()) {
                regDate = rsDate.getDate("date_registered");
            }
            rsDate.close();
            ps.close();
            if (regDate != null) {
                Calendar regCal = Calendar.getInstance();
                regCal.setTime(regDate);
                Calendar nowCal = Calendar.getInstance();
                int monthsDiff = (nowCal.get(Calendar.YEAR) - regCal.get(Calendar.YEAR)) * 12 +
                                 (nowCal.get(Calendar.MONTH) - regCal.get(Calendar.MONTH));
                if (monthsDiff >= 1) {
                    // Reset payments for new month
                    ps = con.prepareStatement("DELETE FROM payments WHERE registration_id=?");
                    ps.setInt(1, Integer.parseInt(updateId));
                    ps.executeUpdate();
                    ps.close();
                    msg = "Payment period reset for new month. ";
                }
            }
            // Insert new payment
            ps = con.prepareStatement("INSERT INTO payments(registration_id, amount_paid, date_paid) VALUES (?, ?, CURDATE())");
            ps.setInt(1, Integer.parseInt(updateId));
            ps.setDouble(2, paymentAmount);
            ps.executeUpdate();
            ps.close();
            msg += "Payment updated successfully.";
        } catch (Exception e) {
            msg = "Error updating payment: " + e.getMessage();
        } finally {
            if (ps != null) ps.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Student Registrations</title>
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <style>
        /* General */
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Roboto', sans-serif;
            background-color: #f4f6fa;
            color: #333;
        }
        /* Sidebar */
        .sidebar {
            width: 220px;
            height: 100vh;
            position: fixed;
            top: 0;
            left: 0;
            background-color: #2c3e50;
            color: #fff;
            display: flex;
            flex-direction: column;
            padding-top: 40px;
            transition: all 0.3s ease;
        }
        .sidebar h2 {
            text-align: center;
            margin-bottom: 40px;
            font-size: 24px;
            letter-spacing: 1px;
        }
        .sidebar a {
            display: block;
            padding: 15px 25px;
            color: #fff;
            text-decoration: none;
            font-weight: 500;
            border-radius: 5px;
            margin: 5px 10px;
            transition: all 0.3s ease;
        }
        .sidebar a:hover {
            background-color: #34495e;
            transform: translateX(5px);
        }
        /* Main Content */
        .main {
            margin-left: 220px;
            padding: 30px 40px;
            transition: all 0.3s ease;
        }
        .header {
            font-size: 28px;
            margin-bottom: 30px;
            font-weight: 500;
            color: #2c3e50;
        }
        /* Message */
        .message { margin-top: 15px; color: green; font-weight: 500; }
        /* Table */
        table { width: 100%; border-collapse: collapse; margin-top: 20px; background: #fff; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }
        th, td { padding: 12px; text-align: center; border-bottom: 1px solid #eee; }
        th { background-color: #3498db; color: #fff; font-weight: 500; }
        tr:hover { background-color: #f1f6f9; }
        .delete-btn { color: red; text-decoration: none; font-weight: 500; }
        .update-btn { color: #2980b9; font-weight: 500; }
        input.payment { width: 70px; padding: 4px; }
        /* Responsive */
        @media (max-width: 768px) {
            .sidebar {
                width: 60px;
                padding-top: 20px;
            }
            .sidebar h2 { display: none; }
            .sidebar a { padding: 12px 10px; font-size: 14px; }
            .main { margin-left: 60px; padding: 20px; }
            .header { font-size: 22px; }
        }
        @media (max-width: 480px) {
            table { font-size: 14px; }
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>HOSTEL FLOW</h2>
        <a href="dashboard_admin.jsp">📊 Dashboard</a>
        <a href="room.jsp">🏠 Rooms</a>
        <a href="manage_registration.jsp">👥 Students</a>
        <a href="complaints.jsp">⚠️ Complaints</a>
        <a href="room_requests_admin.jsp">📥 Requests</a>
    </div>
    <div class="main">
        <div class="header">👥 Registered Students</div>
        <div class="message"><%= msg %></div>
        <table>
            <tr>
                <th>ID</th><th>Name</th><th>Email</th><th>Room</th><th>Seater</th>
                <th>Total Fees</th><th>Amount Paid</th><th>Fees Status</th><th>Date Registered</th><th>Action</th>
            </tr>
            <%
                Statement st = null;
                ResultSet rs = null;
                try {
                    st = con.createStatement();
                    rs = st.executeQuery(
                        "SELECT reg.id, u.name, u.email, r.room_number, r.seater, r.fees, " +
                        "IFNULL(SUM(p.amount_paid),0) AS amount_paid, reg.date_registered " +
                        "FROM registrations reg " +
                        "JOIN users u ON reg.user_id = u.id " +
                        "JOIN rooms r ON reg.room_id = r.id " +
                        "LEFT JOIN payments p ON reg.id = p.registration_id " +
                        "GROUP BY reg.id ORDER BY reg.id DESC"
                    );
                    while(rs.next()) {
                        double totalFees = rs.getDouble("fees");
                        double amountPaid = rs.getDouble("amount_paid");
                        String feesStatus = amountPaid >= totalFees ? "Paid Fully" : "Pending: " + (totalFees - amountPaid);
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("name") %></td>
                <td><%= rs.getString("email") %></td>
                <td><%= rs.getString("room_number") %></td>
                <td><%= rs.getInt("seater") %></td>
                <td><%= totalFees %></td>
                <td>
                    <%= amountPaid %>
                    <form style="display:inline-flex; gap:5px; margin-left:5px;" method="post" action="manage_registration.jsp">
                        <input type="hidden" name="update" value="<%= rs.getInt("id") %>">
                        <input type="number" step="0.01" name="payment_amount" class="payment" placeholder="Add">
                        <button type="submit" class="update-btn">💰</button>
                    </form>
                </td>
                <td><%= feesStatus %></td>
                <td><%= rs.getDate("date_registered") %></td>
                <td><a href="manage_registration.jsp?delete=<%= rs.getInt("id") %>" class="delete-btn">Delete</a></td>
            </tr>
            <%
                    }
                } catch(Exception e) {
                    out.println("<tr><td colspan='10'>Error loading registrations: "+e.getMessage()+"</td></tr>");
                } finally {
                    if(rs != null) rs.close();
                    if(st != null) st.close();
                    if(con != null) con.close();
                }
            %>
        </table>
    </div>
</body>
</html>