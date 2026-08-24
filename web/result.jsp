<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Same session check as index.jsp - don't let anyone view results without logging in.
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Route Finder - Result</title>
    <style>
        body { font-family: Arial, sans-serif; margin:0; padding:0; }
        #topBar { background:#2b6cb0; color:#fff; padding:10px 25px; font-size:13px;
                  display:flex; justify-content:space-between; align-items:center; }
        #topBar a { color:#fff; }
        #routeBar { background:#1e4e8c; color:#fff; padding:12px 25px; }
        #info { padding:15px 25px; background:#f7f7f7; border-bottom:1px solid #ddd; }
        #info p { margin:4px 0; font-size:15px; }
        #map { height:60vh; width:100%; }
        .highlight { font-weight:bold; color:#1e4e8c; }
        #altRoutes { padding:10px 25px; background:#fff; border-bottom:1px solid #ddd; }
        .routeOption { display:inline-block; padding:8px 14px; margin:5px 8px 5px 0;
                       border:1px solid #2b6cb0; border-radius:4px; cursor:pointer; font-size:13px; }
        .routeOption.selected { background:#2b6cb0; color:#fff; }
    </style>
</head>
<body>

<div id="topBar">
    <span>Welcome, ${sessionScope.username}</span>
    <a href="LogoutServlet">Logout</a>
</div>

<div id="routeBar">
    <h2 style="margin:0;">Route: ${sourceAddressHtml} &rarr; ${destAddressHtml}</h2>
    <a href="index.jsp" style="color:#fff;">&laquo; Search another route</a>
</div>

<div id="info">
    <p>Route distance: <span class="highlight" id="distanceText">calculating...</span></p>
    <p>Estimated time (Google, traffic-aware): <span class="highlight" id="durationText">calculating...</span></p>
    <p>Estimated time at your average speed of ${avgSpeed} km/h: <span class="highlight" id="manualTimeText">calculating...</span></p>
    <p>Live location: <span class="highlight" id="liveLocationStatus">waiting for permission...</span></p>
</div>


<div id="altRoutes"></div>

<div id="map"></div>

<script>
   
    var sourceAddress = "${sourceAddressJs}";
    var destAddress = "${destAddressJs}";
    var avgSpeed = ${avgSpeed};

    var map;
    var directionsService;
    var directionsRenderer;
    var currentResult; 

    var liveMarker = null; 
    var watchId = null;   

    function initMap() {
        map = new google.maps.Map(document.getElementById("map"), {
            zoom: 12,
            center: { lat: 20.5937, lng: 78.9629 } 
        });

        directionsService = new google.maps.DirectionsService();
        directionsRenderer = new google.maps.DirectionsRenderer();
        directionsRenderer.setMap(map);

        calculateAndDisplayRoute();
        startLiveLocationTracking();
        
    }

    function calculateAndDisplayRoute() {
        directionsService.route(
            {
                origin: sourceAddress,
                destination: destAddress,
                travelMode: google.maps.TravelMode.DRIVING,
                provideRouteAlternatives: true 
            },
            function (result, status) {
                if (status === "OK") {
                    currentResult = result;
                    directionsRenderer.setDirections(result);
                    showRoute(0); 
                    buildAlternateRouteButtons(result.routes);
                } else {
                    document.getElementById("distanceText").textContent = "Could not find route (" + status + ")";
                    document.getElementById("durationText").textContent = "-";
                    document.getElementById("manualTimeText").textContent = "-";
                    alert("Directions request failed: " + status +
                          "\nCheck that both addresses are valid and your Google API key is correctly set.");
                }
            }
        );
    }

   
   function showRoute(routeIndex) {
    
    directionsRenderer.setRouteIndex(routeIndex);

    
    var route = currentResult.routes[routeIndex];

    
    var totalDistanceMeters = 0;
    var totalDurationSeconds = 0;

    for (var i = 0; i < route.legs.length; i++) {
        totalDistanceMeters += route.legs[i].distance.value;
        totalDurationSeconds += route.legs[i].duration.value;
    }

   
    var distanceKm = totalDistanceMeters / 1000;

   
    var durationMinutes = Math.round(totalDurationSeconds / 60);

    
    document.getElementById("distanceText").textContent =
        distanceKm.toFixed(2) + " km";

    
    document.getElementById("durationText").textContent =
        durationMinutes + " minutes";

  
    var manualMinutes = Math.round((distanceKm / avgSpeed) * 60);

    document.getElementById("manualTimeText").textContent =
        manualMinutes + " minutes";

    
    var buttons = document.getElementsByClassName("routeOption");

    for (var i = 0; i < buttons.length; i++) {
        buttons[i].classList.remove("selected");
    }

    if (buttons[routeIndex]) {
        buttons[routeIndex].classList.add("selected");
    }
}



  
  function buildAlternateRouteButtons(routes) {
    var container = document.getElementById("altRoutes");
    container.innerHTML = "";

    if (routes.length <= 1) {
        return;
    }

    var label = document.createElement("span");
    label.textContent = "Route options: ";
    label.style.fontWeight = "bold";
    container.appendChild(label);

    for (var i = 0; i < routes.length; i++) {

      
        var route = routes[i];

        var totalDistance = 0;
        var totalDuration = 0;

        for (var j = 0; j < route.legs.length; j++) {
            totalDistance += route.legs[j].distance.value;
            totalDuration += route.legs[j].duration.value;
        }

        var distanceKm = totalDistance / 1000;
        var durationMinutes = Math.round(totalDuration / 60);

       
        var btn = document.createElement("span");

        btn.className = "routeOption" + (i === 0 ? " selected" : "");

        btn.textContent =
            "Route " + (i + 1) +
            " (" +
            distanceKm.toFixed(2) + " km, " +
            durationMinutes + " minutes)";

       
        (function (routeIndex) {
            btn.onclick = function () {
                showRoute(routeIndex);
            };
        })(i);

        container.appendChild(btn);
    }
}

 
    function startLiveLocationTracking() {
        var liveStatus = document.getElementById("liveLocationStatus");

        if (!navigator.geolocation) {
            liveStatus.textContent = "Live location is not supported by this browser.";
            return;
        }

        watchId = navigator.geolocation.watchPosition(
            function (position) {
                var currentSpot = {
                    lat: position.coords.latitude,
                    lng: position.coords.longitude
                };

                if (liveMarker === null) {
                   
                    liveMarker = new google.maps.Marker({
                        position: currentSpot,
                        map: map,
                        title: "You are here",
                        icon: "https://maps.google.com/mapfiles/ms/icons/blue-dot.png"
                    });
                } else {
                   
                    liveMarker.setPosition(currentSpot);
                }

                liveStatus.textContent = "tracking (updated just now)";
            },
            function (error) {
                liveStatus.textContent = "could not get live location (" + error.message + ")";
            },
            {
                enableHighAccuracy: true, 
                maximumAge: 0,            
                timeout: 15000           
            }
        );
    }

    function stopLiveLocationTracking() {
        if (watchId !== null) {
            navigator.geolocation.clearWatch(watchId);
        }
    } 

    window.addEventListener("beforeunload", stopLiveLocationTracking);
</script>

<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY_HERE&callback=initMap" async defer></script>

</body>
</html>
