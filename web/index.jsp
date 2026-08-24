<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.LocationDAO, model.LocationModel, java.util.List, util.EscapeUtil" %>
<%
  
   
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int loggedInUserId = (Integer) session.getAttribute("userId");
%>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Route Finder - Enter Locations</title>
    <style>
        body { font-family: Arial, sans-serif; background:#f2f2f2; margin:0; padding:0 0 40px; }
        #topBar { background:#2b6cb0; color:#fff; padding:10px 25px; font-size:13px;
                  display:flex; justify-content:space-between; align-items:center; }
        #topBar a { color:#fff; }
        .box { max-width:520px; margin:40px auto 0; background:#fff; padding:25px 30px; border-radius:8px;
               box-shadow: 0 2px 8px rgba(0,0,0,0.15); }
        h2 { text-align:center; color:#333; }
        label { display:block; margin-top:15px; font-weight:bold; color:#444; }
        input[type=text], input[type=number] {
            width:100%; padding:8px; margin-top:5px; box-sizing:border-box;
            border:1px solid #ccc; border-radius:4px;
        }
        button { margin-top:20px; width:100%; padding:10px; border:none; border-radius:4px;
                 background:#2b6cb0; color:#fff; font-size:16px; cursor:pointer; }
        button:hover { background:#1e4e8c; }
        #locBtn { background:#38a169; margin-top:8px; }
        #locBtn:hover { background:#276749; }
        #locStatus { font-size:13px; color:#555; margin-top:5px; }
        .error { background:#fed7d7; color:#822727; padding:10px; border-radius:4px; margin-top:15px; }
        table { width:100%; border-collapse:collapse; margin-top:10px; font-size:13px; }
        th, td { text-align:left; padding:6px; border-bottom:1px solid #eee; }
        th { color:#666; }
    </style>
</head>
<body>

<div id="topBar">
    <span>Welcome, ${sessionScope.username}</span>
    <a href="LogoutServlet">Logout</a>
</div>

<div class="box">
    <h2>Find Best Route</h2>

    <%-- Show a validation error message if the servlet sent us back here --%>
    <%
        String errorMessage = (String) request.getAttribute("errorMessage");
        if (errorMessage != null) {
    %>
        <div class="error"><%= errorMessage %></div>
    <%
        }
    %>

   
    <form action="LocationServlet" method="post" onsubmit="return validateForm()">

        <label>Source Address</label>
        <input type="text" name="sourceAddress" id="sourceAddress" placeholder="e.g. Connaught Place, Delhi" required>

        <button type="button" id="locBtn" onclick="useMyLocation()">Use My Current Location</button>
        <div id="locStatus"></div>

        <input type="hidden" name="sourceLat" id="sourceLat">
        <input type="hidden" name="sourceLng" id="sourceLng">

        <label>Destination Address</label>
        <input type="text" name="destAddress" id="destAddress" placeholder="e.g. India Gate, Delhi" required>

        <label>Average Speed you expect (km/h)</label>
        <input type="number" name="avgSpeed" id="avgSpeed" value="40" min="1">

        <button type="submit">Show Best Route</button>
    </form>

    <%-- RECENT SEARCHES for THIS logged-in user only --%>
    <%
        LocationDAO dao = new LocationDAO();
        List<LocationModel> recentSearches = dao.getRecentSearches(loggedInUserId);
        if (recentSearches != null && !recentSearches.isEmpty()) {
    %>
        <h3 style="margin-top:25px;">Your Recent Searches</h3>
        <table>
            <tr><th>Source</th><th>Destination</th><th>Speed</th></tr>
            <%
                for (LocationModel item : recentSearches) {
            %>
            <tr>
                <td><%= EscapeUtil.escapeHtml(item.getSourceAddress()) %></td>
                <td><%= EscapeUtil.escapeHtml(item.getDestAddress()) %></td>
                <td><%= (int) item.getAvgSpeed() %> km/h</td>
            </tr>
            <%
                }
            %>
        </table>
    <%
        }
    %>
</div>

<script>
  
    function useMyLocation() {
        var status = document.getElementById("locStatus");
        if (!navigator.geolocation) {
            status.textContent = "Geolocation is not supported by this browser.";
            return;
        }
        status.textContent = "Getting your location...";
        navigator.geolocation.getCurrentPosition(
            function (position) {
                document.getElementById("sourceLat").value = position.coords.latitude;
                document.getElementById("sourceLng").value = position.coords.longitude;
                document.getElementById("sourceAddress").value =
                    position.coords.latitude.toFixed(6) + "," + position.coords.longitude.toFixed(6);
                status.textContent = "Location captured. You can edit the text if you want.";
            },
            function (error) {
                status.textContent = "Could not get location: " + error.message;
            }
        );
    }

    function validateForm() {
        var src = document.getElementById("sourceAddress").value.trim();
        var dest = document.getElementById("destAddress").value.trim();
        if (src === "" || dest === "") {
            alert("Please fill in both source and destination.");
            return false;
        }
        return true;
    }


    function initAutocomplete() {
        var sourceInput = document.getElementById("sourceAddress");
        var destInput = document.getElementById("destAddress");
        new google.maps.places.Autocomplete(sourceInput);
        new google.maps.places.Autocomplete(destInput);
    }
</script>


<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY_HERE&libraries=places&callback=initAutocomplete" async defer></script>

</body>
</html>
