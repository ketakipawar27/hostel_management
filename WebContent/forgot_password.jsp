<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>

<%
    String msg = "";
    String question = null;
    String email = request.getParameter("email");
    String stage = request.getParameter("stage");

    if ("getQuestion".equals(stage)) {
        PreparedStatement ps = con.prepareStatement("SELECT security_question FROM users WHERE email=?");
        ps.setString(1, email);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            question = rs.getString("security_question");
        } else {
            msg = "❌ No account found with that email.";
        }
        rs.close();
        ps.close();
    } 
    else if ("resetPassword".equals(stage)) {
        String answer = request.getParameter("answer").trim().toLowerCase();
        String newPass = request.getParameter("new_password");

        PreparedStatement ps = con.prepareStatement("SELECT * FROM users WHERE email=? AND security_answer=?");
        ps.setString(1, email);
        ps.setString(2, answer);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            PreparedStatement ps2 = con.prepareStatement("UPDATE users SET password=? WHERE email=?");
            ps2.setString(1, newPass);
            ps2.setString(2, email);
            ps2.executeUpdate();
            msg = "✅ Password reset successful! You can now login.";
            ps2.close();
        } else {
            msg = "❌ Incorrect answer. Please try again.";
            question = request.getParameter("question");
        }
        rs.close();
        ps.close();
    }

    if (con != null) con.close();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Forgot Password | Hostel Flow</title>
    <style>
        /* Same style as register.jsp */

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
        input[type="email"],
        input[type="password"] {
            width: 100%;
            padding: 12px;
            margin-top: 6px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s ease;
        }

        input:focus {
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

        .back-link {
            display: inline-block;
            margin-top: 20px;
            font-size: 14px;
            color: #2980b9;
            text-decoration: none;
            transition: color 0.3s;
        }

        .back-link:hover {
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
        <h2>🔑 Forgot Password</h2>

        <% if (question == null) { %>
            <form method="post">
                <input type="hidden" name="stage" value="getQuestion">
                <label>Enter your registered email</label>
                <input type="email" name="email" placeholder="Enter your email" required>
                <button type="submit">Next</button>
            </form>
        <% } else { %>
            <form method="post">
                <input type="hidden" name="stage" value="resetPassword">
                <input type="hidden" name="email" value="<%= email %>">
                <input type="hidden" name="question" value="<%= question %>">

                <label>Security Question</label>
                <input type="text" value="<%= question %>" readonly>

                <label>Your Answer</label>
                <input type="text" name="answer" placeholder="Enter your answer" required>

                <label>New Password</label>
                <input type="password" name="new_password" placeholder="Enter new password" required>

                <button type="submit">Reset Password</button>
            </form>
        <% } %>

        <p class="message"><%= msg %></p>
        <a href="login.jsp" class="back-link">⬅ Back to Login</a>
    </div>
</body>
</html>
