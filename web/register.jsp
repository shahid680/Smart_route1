<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Route Finder - Register</title>
    <style>
        body { font-family: Arial, sans-serif; background:#f2f2f2; margin:0; padding:60px 20px; }
        .box { max-width:380px; margin:auto; background:#fff; padding:25px 30px; border-radius:8px;
               box-shadow: 0 2px 8px rgba(0,0,0,0.15); }
        h2 { text-align:center; color:#333; }
        label { display:block; margin-top:15px; font-weight:bold; color:#444; }
        input[type=text], input[type=password] {
            width:100%; padding:8px; margin-top:5px; box-sizing:border-box;
            border:1px solid #ccc; border-radius:4px;
        }
        button { margin-top:20px; width:100%; padding:10px; border:none; border-radius:4px;
                 background:#38a169; color:#fff; font-size:16px; cursor:pointer; }
        button:hover { background:#276749; }
        .error { background:#fed7d7; color:#822727; padding:10px; border-radius:4px; margin-top:15px; font-size:13px; }
        .switchLink { text-align:center; margin-top:15px; font-size:13px; }
        .hint { font-size:12px; color:#777; margin-top:4px; }
    </style>
</head>
<body>
<div class="box">
    <h2>Create Account</h2>

    <%-- Show a validation error if RegisterServlet sent us back here --%>
    <%
        String errorMessage = (String) request.getAttribute("errorMessage");
        if (errorMessage != null) {
    %>
        <div class="error"><%= errorMessage %></div>
    <%
        }
    %>

    <form action="RegisterServlet" method="post" onsubmit="return validateForm()">
        <label>Username</label>
        <input type="text" name="username" id="username" required autofocus>

        <label>Password</label>
        <input type="password" name="password" id="password" required>
        <div class="hint">At least 4 characters</div>

        <label>Confirm Password</label>
        <input type="password" name="confirmPassword" id="confirmPassword" required>

        <button type="submit">Register</button>
    </form>

    <p class="switchLink">Already have an account? <a href="login.jsp">Login here</a></p>
</div>

<script>
   
    function validateForm() {
        var password = document.getElementById("password").value;
        var confirmPassword = document.getElementById("confirmPassword").value;
        if (password !== confirmPassword) {
            alert("Passwords do not match.");
            return false;
        }
        return true;
    }
</script>
</body>
</html>
