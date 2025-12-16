<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    int adminId = session.getAttribute("admin_id") != null ? (Integer) session.getAttribute("admin_id") : -1;
    if (adminId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }
    String msg = "";
    PreparedStatement ps = null;
    ResultSet rs = null;
    Statement st = null;
    String approveId = request.getParameter("approve");
    if (approveId != null) {
        try {
            ps = con.prepareStatement("SELECT user_id, room_id FROM room_requests WHERE id=?");
            ps.setInt(1, Integer.parseInt(approveId));
            rs = ps.executeQuery();
            if (rs.next()) {
                int userId = rs.getInt("user_id");
                int roomId = rs.getInt("room_id");
                ps = con.prepareStatement("SELECT COUNT(*) FROM registrations WHERE user_id=?");
                ps.setInt(1, userId);
                ResultSet rsCheck = ps.executeQuery();
                boolean hasRegistration = rsCheck.next() && rsCheck.getInt(1) > 0;
                rsCheck.close();
                if (hasRegistration) {
                    ps = con.prepareStatement("UPDATE registrations SET room_id=?, date_registered=CURDATE() WHERE user_id=?");
                    ps.setInt(1, roomId);
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                } else {
                    ps = con.prepareStatement("INSERT INTO registrations(user_id, room_id, date_registered) VALUES (?, ?, CURDATE())");
                    ps.setInt(1, userId);
                    ps.setInt(2, roomId);
                    ps.executeUpdate();
                }
                ps = con.prepareStatement("UPDATE room_requests SET status='Approved' WHERE id=?");
                ps.setInt(1, Integer.parseInt(approveId));
                ps.executeUpdate();
                msg = "Request approved.";
            }
        } catch (Exception e) {
            msg = "Error approving request: " + e.getMessage();
        } finally {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Room Requests</title>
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
        .message { margin-bottom: 20px; color: green; font-weight: 500; }
        /* Table */
        table { width: 100%; border-collapse: collapse; margin-top: 10px; background: #fff; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }
        th, td { padding: 12px; text-align: center; border-bottom: 1px solid #eee; }
        th { background-color: #3498db; color: #fff; font-weight: 500; }
        tr:hover { background-color: #f1f6f9; }
        /* Status badges and buttons */
        .status-pending { color: #fff; background-color: #e74c3c; padding: 5px 10px; border-radius: 12px; font-weight: 500; }
        .status-approved { color: #fff; background-color: #2ecc71; padding: 5px 10px; border-radius: 12px; font-weight: 500; }
        .btn-approve { color: #fff; background-color: #3498db; padding: 5px 10px; border-radius: 6px; text-decoration: none; font-weight: 500; transition: 0.3s; }
        .btn-approve:hover { background-color: #2980b9; }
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
            th, td { padding: 8px; }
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
        <div class="header">📋 Room Requests</div>
        <div class="message"><%= msg %></div>
        <table>
            <tr>
                <th>ID</th>
                <th>User</th>
                <th>Room</th>
                <th>Status</th>
                <th>Date</th>
                <th>Action</th>
            </tr>
            <%
                try {
                    st = con.createStatement();
                    rs = st.executeQuery("SELECT rr.id, u.name, r.room_number, rr.status, rr.request_date FROM room_requests rr JOIN users u ON rr.user_id=u.id JOIN rooms r ON rr.room_id=r.id ORDER BY rr.id DESC");
                    while (rs.next()) {
                        String status = rs.getString("status");
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("name") %></td>
                <td><%= rs.getString("room_number") %></td>
                <td>
                    <% if ("Pending".equals(status)) { %>
                        <span class="status-pending">Pending</span>
                    <% } else { %>
                        <span class="status-approved">Approved</span>
                    <% } %>
                </td>
                <td><%= rs.getDate("request_date") %></td>
                <td>
                    <% if ("Pending".equals(status)) { %>
                        <a href="room_requests_admin.jsp?approve=<%= rs.getInt("id") %>" class="btn-approve">Approve</a>
                    <% } else { %>
                        -
                    <% } %>
                </td>
            </tr>
            <%
                    }
                } catch (Exception e) {
                    out.println("<tr><td colspan='6'>Error loading requests: " + e.getMessage() + "</td></tr>");
                } finally {
                    if (rs != null) rs.close();
                    if (st != null) st.close();
                    if (con != null) con.close();
                }
            %>
        </table>
    </div>
</body>
</html>