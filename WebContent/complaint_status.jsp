<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    int userId = session.getAttribute("user_id") != null ? (Integer) session.getAttribute("user_id") : -1;
    if (userId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }
    PreparedStatement ps = null;
    ResultSet rs = null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Complaint Status</title>
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Roboto', sans-serif; background-color: #f4f6fa; color: #333; }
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
        .container {
            background: #fff;
            padding: 25px 30px;
            border-radius: 12px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.05);
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }
        th, td {
            padding: 12px 10px;
            text-align: center;
            border-bottom: 1px solid #eee;
        }
        th {
            background-color: #3498db;
            color: #fff;
            font-weight: 500;
        }
        tr:hover {
            background-color: #f1f6f9;
        }
        tr:nth-child(even) {
            background-color: #f9f9f9;
        }
        .status-pending {
            color: #e67e22;
            font-weight: bold;
        }
        .status-resolved {
            color: #2ecc71;
            font-weight: bold;
        }
        /* Responsive */
        @media (max-width: 768px) {
            .sidebar {
                width: 60px;
                padding-top: 20px;
            }
            .sidebar h2 {
                display: none;
            }
            .sidebar a {
                padding: 12px 10px;
                font-size: 14px;
            }
            .main {
                margin-left: 60px;
                padding: 20px;
            }
            .header {
                font-size: 22px;
            }
        }
        @media (max-width: 480px) {
            table, th, td {
                font-size: 14px;
            }
            .container {
                padding: 20px;
            }
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>HOSTEL FLOW</h2>
        <a href="dashboard_user.jsp">👤 Dashboard</a>
        <a href="complaint_register.jsp">⚠️ Lodge Complaint</a>
        <a href="complaint_status.jsp">📄 Complaint Status</a>
        <a href="feedback_submit.jsp">💬 Submit Feedback</a>
    </div>
    <div class="main">
        <div class="header">📄 Your Complaint Status</div>
        <div class="container">
            <table>
                <tr>
                    <th>ID</th>
                    <th>Complaint</th>
                    <th>Status</th>
                    <th>Date Submitted</th>
                </tr>
                <%
                    try {
                        ps = con.prepareStatement("SELECT id, complaint, status, date_submitted FROM complaints WHERE user_id=? ORDER BY id DESC");
                        ps.setInt(1, userId);
                        rs = ps.executeQuery();
                        while (rs.next()) {
                            String status = rs.getString("status");
                %>
                <tr>
                    <td><%= rs.getInt("id") %></td>
                    <td><%= rs.getString("complaint") %></td>
                    <td class="<%= "Pending".equals(status) ? "status-pending" : "status-resolved" %>"><%= status %></td>
                    <td><%= rs.getDate("date_submitted") %></td>
                </tr>
                <%
                        }
                    } catch (Exception e) {
                        out.println("<tr><td colspan='4'>Error loading complaints: " + e.getMessage() + "</td></tr>");
                    } finally {
                        if (rs != null) rs.close();
                        if (ps != null) ps.close();
                        if (con != null) con.close();
                    }
                %>
            </table>
        </div>
    </div>
</body>
</html>