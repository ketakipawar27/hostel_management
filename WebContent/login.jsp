<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>

<%
    String msg = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String input = request.getParameter("username").trim().toLowerCase();
        String password = request.getParameter("password").trim();
        String role = request.getParameter("role");

        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            if ("admin".equals(role)) {
                ps = con.prepareStatement("SELECT * FROM admin WHERE username=? AND password=?");
            } else {
                ps = con.prepareStatement("SELECT * FROM users WHERE email=? AND password=?");
            }

            ps.setString(1, input);
            ps.setString(2, password);
            rs = ps.executeQuery();

            if (rs.next()) {
                if ("admin".equals(role)) {
                    session.setAttribute("admin_id", rs.getInt("id"));
                    response.sendRedirect("dashboard_admin.jsp");
                } else {
                    session.setAttribute("user_id", rs.getInt("id"));
                    response.sendRedirect("dashboard_user.jsp");
                }
                return;
            } else {
                msg = "❌ Invalid credentials. Please try again.";
            }
        } catch (Exception e) {
            msg = "⚠️ Error: " + e.getMessage();
        } finally {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login | Hostel Flow</title>
    <style>
        /* Same beautiful style as register.jsp */

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #74ebd5 0%, #ACB6E5 100%);
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .container {
            width: 420px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 16px;
            box-shadow: 0 12px 25px rgba(0, 0, 0, 0.15);
            padding: 40px 35px;
            text-align: center;
            backdrop-filter: blur(8px);
            animation: fadeIn 0.8s ease-in-out;
        }

        h2 {
            font-size: 26px;
            color: #2c3e50;
            margin-bottom: 25px;
            font-weight: 600;
            letter-spacing: 0.5px;
        }

        label {
            display: block;
            margin-top: 12px;
            color: #555;
            text-align: left;
            font-weight: 500;
        }

        input[type="text"],
        input[type="password"],
        select {
            width: 100%;
            padding: 12px;
            margin-top: 6px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s ease;
        }

        input:focus,
        select:focus {
            border-color: #3498db;
            box-shadow: 0 0 6px rgba(52, 152, 219, 0.4);
            outline: none;
        }

        button {
            width: 100%;
            padding: 14px;
            margin-top: 20px;
            background: linear-gradient(135deg, #3498db, #2ecc71);
            border: none;
            color: white;
            font-size: 16px;
            font-weight: 500;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
        }

        button:hover {
            background: linear-gradient(135deg, #2980b9, #27ae60);
            transform: translateY(-3px);
            box-shadow: 0 6px 14px rgba(0,0,0,0.15);
        }

        .message {
            margin-top: 18px;
            font-size: 14px;
            font-weight: 500;
            color: <%= msg.startsWith("✅") ? "#27ae60" : "#e74c3c" %>;
        }

        .links {
            margin-top: 20px;
        }

        .links a {
            display: inline-block;
            font-size: 14px;
            color: #2980b9;
            text-decoration: none;
            margin: 5px 8px;
            transition: color 0.3s;
        }

        .links a:hover {
            color: #1b5c8c;
            text-decoration: underline;
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>🔐 Login to Hostel Flow</h2>

        <form method="post">
            <label>Role</label>
            <select name="role" required>
                <option value="admin">Admin</option>
                <option value="user">User</option>
            </select>

            <label>Username / Email</label>
            <input type="text" name="username" placeholder="Enter your username or email" required>

            <label>Password</label>
            <input type="password" name="password" placeholder="Enter your password" required>

            <button type="submit">Login</button>
        </form>

        <p class="message"><%= msg %></p>

        <div class="links">
            <a href="forgot_password.jsp">Forgot Password?</a> |
            <a href="register.jsp">Create Account</a> |
            <a href="index.jsp">⬅ Back to Home</a>
        </div>
    </div>
</body>
</html>
