<%@ page import="java.sql.*" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%!
    String h(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    if (session.getAttribute("cid") != null) {
        response.sendRedirect("booking.html");
        return;
    }
    request.setCharacterEncoding("UTF-8");
    String loginError = null, regError = null;
    String lMobile = "", name = "", rMobile = "";
    boolean showRegister = "register".equals(request.getParameter("mode"));

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");

        if ("login".equals(action)) {
            lMobile = request.getParameter("mobile").trim();
%>
<%@ include file="dbconnect.jsp" %>
<%
            try {
                PreparedStatement ps = con.prepareStatement(
                    "SELECT id, name FROM customer WHERE mobile=? AND password=SHA2(?,256)");
                ps.setString(1, lMobile);
                ps.setString(2, request.getParameter("password"));
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    session.setAttribute("cid", rs.getInt("id"));
                    session.setAttribute("cname", rs.getString("name"));
                    session.setMaxInactiveInterval(30 * 60);
                    con.close();
                    response.sendRedirect("booking.html");
                    return;
                }
                loginError = "Wrong mobile number or password.";
                con.close();
            } catch (Exception e) {
                loginError = "Error: " + e;
            }

        } else if ("register".equals(action)) {
            showRegister = true;
            name = request.getParameter("name").trim();
            rMobile = request.getParameter("mobile").trim();
            String password = request.getParameter("password");

            if (name.length() < 2) regError = "Please enter your name.";
            else if (!rMobile.matches("[6-9][0-9]{9}")) regError = "Enter a valid 10-digit mobile number.";
            else if (password == null || password.length() < 6) regError = "Password must be at least 6 characters.";

            if (regError == null) {
%>
<%@ include file="dbconnect.jsp" %>
<%
                try {
                    PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO customer(name, mobile, password) VALUES (?,?,SHA2(?,256))",
                        Statement.RETURN_GENERATED_KEYS);
                    ps.setString(1, name);
                    ps.setString(2, rMobile);
                    ps.setString(3, password);
                    ps.executeUpdate();
                    ResultSet keys = ps.getGeneratedKeys();
                    keys.next();
                    int newId = keys.getInt(1);
                    con.close();
                    session.setAttribute("cid", newId);
                    session.setAttribute("cname", name);
                    session.setMaxInactiveInterval(30 * 60);
                    response.sendRedirect("add_vehicle.jsp");
                    return;
                } catch (SQLIntegrityConstraintViolationException e) {
                    con.close();
                    regError = "This mobile number is already registered. Please sign in.";
                } catch (Exception e) {
                    regError = "Error: " + e;
                }
            }
        }
    }
%>
<%@ include file="header.jsp" %>
<style>
.auth-wrap { position: relative; overflow: hidden; width: 900px; max-width: 100%; min-height: 560px;
    margin: 10px auto 30px; background: #fff; border-radius: 14px; box-shadow: 0 14px 40px rgba(15,42,67,.18); }

.auth-wrap .form-box { position: absolute; top: 0; height: 100%; width: 50%; padding: 0 44px;
    display: flex; flex-direction: column; justify-content: center; background: #fff; transition: all .6s ease-in-out; }
.auth-wrap .form-box h2 { margin: 0 0 6px; text-align: center; color: #0f2a43; font-size: 30px; }
.auth-wrap .form-box h2::after { content: ""; display: block; width: 44px; height: 4px; margin: 10px auto 0; background: #F28C28; border-radius: 2px; }
.auth-wrap .hint { text-align: center; color: #64748b; font-size: 14px; margin: 10px 0 14px; }

.auth-wrap input, .auth-wrap select { width: 100%; padding: 12px 14px; margin: 6px 0; border: none; border-radius: 8px;
    background: #eef2f7; font-size: 14px; color: #1f2937; }
.auth-wrap input:focus, .auth-wrap select:focus { outline: 2px solid #2563EB; background: #fff; }

.auth-wrap .auth-btn { display: block; margin: 16px auto 0; padding: 12px 46px; border: none; border-radius: 24px;
    background: #2563EB; color: #fff; font-weight: 600; font-size: 13px; letter-spacing: 1px; text-transform: uppercase; cursor: pointer; }
.auth-wrap .auth-btn:hover { background: #1d4ed8; }
.auth-wrap .auth-err { background: #fee2e2; color: #991b1b; padding: 10px 12px; border-radius: 8px; font-size: 13px; margin: 8px 0 4px; }

.auth-wrap .admin-link { margin-top: 26px; padding-top: 14px; border-top: 1px solid #e5e7eb; text-align: center; font-size: 13px; color: #64748b; }
.auth-wrap .admin-link a { color: #2563EB; font-weight: 600; text-decoration: none; }
.auth-wrap .admin-link a:hover { text-decoration: underline; }

.auth-wrap .sign-in { left: 0; z-index: 2; }
.auth-wrap .sign-up { left: 0; opacity: 0; z-index: 1; visibility: hidden; }
.auth-wrap.right-panel-active .sign-in { transform: translateX(100%); visibility: hidden; }
.auth-wrap.right-panel-active .sign-up { transform: translateX(100%); opacity: 1; z-index: 5; visibility: visible; }

.auth-wrap .overlay-box { position: absolute; top: 0; left: 50%; width: 50%; height: 100%; overflow: hidden;
    transition: transform .6s ease-in-out; z-index: 100; }
.auth-wrap.right-panel-active .overlay-box { transform: translateX(-100%); }
.auth-wrap .overlay { position: relative; left: -100%; height: 100%; width: 200%; color: #fff;
    background: linear-gradient(135deg, #173A5A, #0F2A43); transition: transform .6s ease-in-out; }
.auth-wrap.right-panel-active .overlay { transform: translateX(50%); }
.auth-wrap .overlay-panel { position: absolute; top: 0; height: 100%; width: 50%; padding: 0 40px;
    display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center;
    transition: transform .6s ease-in-out; }
.auth-wrap .overlay-panel h2 { margin: 0 0 10px; font-size: 30px; }
.auth-wrap .overlay-panel p { margin: 0; font-size: 14px; line-height: 1.6; color: #cbd5e1; }
.auth-wrap .overlay-left { transform: translateX(-20%); }
.auth-wrap.right-panel-active .overlay-left { transform: translateX(0); }
.auth-wrap .overlay-right { right: 0; }
.auth-wrap.right-panel-active .overlay-right { transform: translateX(20%); }
.auth-wrap .ghost { margin-top: 22px; padding: 11px 42px; background: transparent; border: 1.5px solid #fff; color: #fff;
    border-radius: 24px; font-weight: 600; font-size: 13px; letter-spacing: 1px; text-transform: uppercase; cursor: pointer; }
.auth-wrap .ghost:hover { background: rgba(255,255,255,.12); }

@media (max-width: 760px) {
    .auth-wrap { min-height: 0; }
    .auth-wrap .form-box { position: static; width: 100%; height: auto; padding: 30px 24px; opacity: 1 !important;
        transform: none !important; visibility: visible !important; }
    .auth-wrap .overlay-box { display: none; }
}
</style>

<div class="auth-wrap <%= showRegister ? "right-panel-active" : "" %>" id="auth">

    <div class="form-box sign-up">
        <h2>Create Account</h2>
        <p class="hint">Next, you will add your vehicle details</p>
        <% if (regError != null) { %><div class="auth-err"><%= regError %></div><% } %>
        <form action="customer_login.jsp" method="post">
            <input type="hidden" name="action" value="register">
            <input type="text" name="name" placeholder="Full name" value="<%= h(name) %>" required>
            <input type="tel" name="mobile" placeholder="Mobile number" maxlength="10"
                   pattern="[6-9][0-9]{9}" title="10-digit mobile number" value="<%= h(rMobile) %>" required>
            <input type="password" name="password" placeholder="Password (at least 6 characters)" minlength="6" required>
            <button class="auth-btn" type="submit">Sign Up</button>
        </form>
    </div>

    <div class="form-box sign-in">
        <h2>Sign In</h2>
        <p class="hint">Use your registered mobile number</p>
        <% if (loginError != null) { %><div class="auth-err"><%= loginError %></div><% } %>
        <form action="customer_login.jsp" method="post">
            <input type="hidden" name="action" value="login">
            <input type="tel" name="mobile" placeholder="Mobile number" maxlength="10" value="<%= h(lMobile) %>" required>
            <input type="password" name="password" placeholder="Password" required>
            <button class="auth-btn" type="submit">Sign In</button>
        </form>
        <div class="admin-link">Are you staff? <a href="login.jsp">Admin Login</a></div>
    </div>

    <div class="overlay-box">
        <div class="overlay">
            <div class="overlay-panel overlay-left">
                <h2>Welcome Back!</h2>
                <p>To keep connected with us, please sign in with your mobile number.</p>
                <button class="ghost" type="button" id="goSignIn">Sign In</button>
            </div>
            <div class="overlay-panel overlay-right">
                <h2>New Here?</h2>
                <p>Register with your mobile number, add your vehicle, then book services in seconds.</p>
                <button class="ghost" type="button" id="goSignUp">Sign Up</button>
            </div>
        </div>
    </div>
</div>

<script>
    var box = document.getElementById("auth");
    document.getElementById("goSignUp").onclick = function () { box.classList.add("right-panel-active"); };
    document.getElementById("goSignIn").onclick = function () { box.classList.remove("right-panel-active"); };
</script>
<%@ include file="footer.jsp" %>