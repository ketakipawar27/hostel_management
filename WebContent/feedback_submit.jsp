<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    int userId = session.getAttribute("user_id") != null ? (Integer) session.getAttribute("user_id") : -1;
    if (userId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }
    String msg = "";
    PreparedStatement ps = null;
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String feedbackText = request.getParameter("feedback").trim();
        try {
            ps = con.prepareStatement("INSERT INTO feedback(user_id, feedback, date_submitted) VALUES (?, ?, CURDATE())");
            ps.setInt(1, userId);
            ps.setString(2, feedbackText);
            int result = ps.executeUpdate();
            msg = result > 0 ? "Feedback submitted successfully." : "Submission failed.";
        } catch (Exception e) {
            msg = "Error: " + e.getMessage();
        } finally {
            if (ps != null) ps.close();
            if (con != null) con.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Submit Feedback</title>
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
            max-width: 650px;
            margin: auto;
            background: #fff;
            padding: 35px;
            border-radius: 12px;
            box-shadow: 0 6px 15px rgba(0,0,0,0.1);
        }
        textarea {
            width: 100%;
            height: 140px;
            padding: 12px;
            margin-top: 12px;
            border: 1px solid #ccc;
            border-radius: 6px;
            resize: none;
            font-size: 15px;
        }
        textarea:focus {
            outline: none;
            border-color: #2ecc71;
        }
        .btn {
            width: 100%;
            padding: 14px;
            margin-top: 20px;
            background-color: #2ecc71;
            color: white;
            border: none;
            font-size: 16px;
            font-weight: 500;
            border-radius: 8px;
            cursor: pointer;
            transition: 0.3s;
        }
        .btn:hover {
            background-color: #27ae60;
        }
        .message {
            margin-top: 18px;
            color: #27ae60;
            text-align: center;
            font-weight: 500;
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
            .container {
                padding: 20px;
            }
            textarea {
                font-size: 14px;
            }
            .btn {
                font-size: 14px;
                padding: 12px;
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
        <div class="header">💬 Submit Feedback</div>
        <div class="container">
            <form method="post">
                <textarea name="feedback" placeholder="Share your thoughts..." required></textarea>
                <button type="submit" class="btn">Send Feedback</button>
            </form>
            <div class="message"><%= msg %></div>
        </div>
    </div>
</body>
</html>