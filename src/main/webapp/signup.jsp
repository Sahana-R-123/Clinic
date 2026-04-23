<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Clinic Appointment - Sign Up</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f4f4;
        }

        .container {
            width: 450px;
            margin: 60px auto;
            background: #fff;
            padding: 30px;
            box-shadow: 0 0 10px #ccc;
            border-radius: 8px;
        }

        h2 {
            text-align: center;
            margin-bottom: 25px;
        }

        label {
            display: block;
            margin-top: 15px;
        }

        input, select {
            width: 100%;
            padding: 10px;
            margin-top: 5px;
            border-radius: 4px;
            border: 1px solid #ccc;
            box-sizing: border-box;
        }

        #specializationField, #availabilityField {
            display: none;
            margin-top: 10px;
        }

        .availability-table {
            display: grid;
            grid-template-columns: auto auto auto auto;
            align-items: center;
            row-gap: 10px;
            column-gap: 10px;
            margin-top: 10px;
        }

        .availability-table label {
            margin: 0;
        }

        .availability-table input[type="checkbox"] {
            transform: scale(1.2);
            margin-right: 5px;
        }

        .availability-table input[type="time"] {
            width: 100px;
            padding: 6px;
        }

        button {
            width: 100%;
            padding: 12px;
            background: #28a745;
            border: none;
            color: #fff;
            font-size: 16px;
            margin-top: 20px;
            cursor: pointer;
            border-radius: 4px;
        }

        button:hover {
            background: #218838;
        }

        .login-link {
            text-align: center;
            margin-top: 15px;
        }
    </style>

    <script>
        function toggleDoctorFields() {
            const role = document.getElementById("role").value;
            const specField = document.getElementById("specializationField");
            const availField = document.getElementById("availabilityField");
            const specInput = document.getElementById("specializationInput");

            if (role === "doctor") {
                specField.style.display = "block";
                availField.style.display = "block";
                specInput.required = true;
            } else {
                specField.style.display = "none";
                availField.style.display = "none";
                specInput.required = false;
                specInput.value = "";

                const days = ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"];
                for(let day of days){
                    document.getElementById(day + "_checkbox").checked = false;
                    document.getElementById(day + "_from").value = "";
                    document.getElementById(day + "_to").value = "";
                    document.getElementById(day + "_from").disabled = true;
                    document.getElementById(day + "_to").disabled = true;
                }

                document.getElementById("availabilityInput").value = "";
            }
        }

        function toggleTimeInputs(checkbox, day) {
            const from = document.getElementById(day + "_from");
            const to = document.getElementById(day + "_to");
            from.disabled = !checkbox.checked;
            to.disabled = !checkbox.checked;
            if (!checkbox.checked) {
                from.value = "";
                to.value = "";
            }
        }

        function isValidTime(timeStr) {
            return /^([01]\d|2[0-3]):([0-5]\d)(:[0-5]\d)?$/.test(timeStr);
        }

        function normalizeTime(t) {
            return t.length === 5 ? t + ":00" : t;
        }

        function collectAvailability() {
            const role = document.getElementById("role").value;
            const availabilityField = document.getElementById("availabilityInput");

            if (role !== "doctor") {
                availabilityField.value = "";
                return true;
            }

            const days = ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"];
            let availabilityData = [];

            for (let day of days) {
                const checkbox = document.getElementById(day + "_checkbox");
                const from = document.getElementById(day + "_from");
                const to = document.getElementById(day + "_to");

                if (checkbox.checked) {
                    const fromTime = from.value;
                    const toTime = to.value;

                    if (!fromTime || !toTime) {
                        alert(`Please fill both 'from' and 'to' times for ${day}.`);
                        return false;
                    }

                    if (!isValidTime(fromTime) || !isValidTime(toTime)) {
                        alert(`Invalid time format for ${day}. Use HH:mm or HH:mm:ss.`);
                        return false;
                    }

                    availabilityData.push(day + ":" + normalizeTime(fromTime) + "-" + normalizeTime(toTime));
                }
            }

            if (availabilityData.length === 0) {
                alert("Please select at least one day with time slots.");
                return false;
            }

            availabilityField.value = availabilityData.join(",");
            return true;
        }

        window.onload = function() {
            toggleDoctorFields();
            document.getElementById("signupForm").addEventListener("submit", function() {
                console.log("Form submitted");
            });
        }
    </script>
</head>
<body>
<div class="container">
    <h2>Sign Up</h2>
    <form id="signupForm" action="signup" method="post" onsubmit="return collectAvailability();">
        <label for="name">Full Name</label>
        <input type="text" name="name" required>

        <label for="email">Email</label>
        <input type="email" name="email" required>

        <label for="password">Password</label>
        <input type="password" name="password" required>

        <label for="role">Role</label>
        <select name="role" id="role" onchange="toggleDoctorFields()" required>
            <option value="">-- Select Role --</option>
            <option value="patient">Patient</option>
            <option value="doctor">Doctor</option>
            <option value="admin">Admin</option>
        </select>

        <div id="specializationField">
            <label for="specialization">Specialization</label>
            <input type="text" name="specialization" id="specializationInput">
        </div>

        <div id="availabilityField">
            <label>Availability</label>
            <div class="availability-table">
                <%
                    String[] days = {"Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"};
                    for (String day : days) {
                %>
                <input type="checkbox" id="<%=day%>_checkbox" onchange="toggleTimeInputs(this, '<%=day%>')">
                <label for="<%=day%>_checkbox"><%=day%></label>
                <input type="time" id="<%=day%>_from" disabled>
                <input type="time" id="<%=day%>_to" disabled>
                <% } %>
            </div>
            <input type="hidden" name="availability" id="availabilityInput">
        </div>

        <button type="submit">Sign Up</button>
        <div class="login-link">
            Already have an account? <a href="login.jsp">Login</a>
        </div>
    </form>
</div>
</body>
</html>
