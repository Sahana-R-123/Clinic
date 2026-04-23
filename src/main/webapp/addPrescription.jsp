<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String appointmentId = request.getParameter("appointmentId");
    String patientId = request.getParameter("patientId");
    String date = new java.text.SimpleDateFormat("dd MMM yyyy").format(new java.util.Date());
%>
<!DOCTYPE html>
<html>
<head>
    <title>Add Prescription</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background: #f8fafc;
            padding: 30px;
            color: #333;
        }

        h2 {
            text-align: center;
            color: #1e3a8a;
            margin-bottom: 5px;
        }

        .date-header {
            text-align: center;
            font-size: 15px;
            color: #555;
            margin-bottom: 30px;
        }

        form {
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.05);
            padding: 35px;
            max-width: 900px;
            margin: auto;
        }

        .med-card {
            background: #f1f5f9;
            border-radius: 12px;
            padding: 25px;
            margin-bottom: 20px;
            border-left: 5px solid #3b82f6;
        }

        .medication {
            margin-bottom: 20px;
        }

        .medication label {
            display: block;
            margin-bottom: 6px;
            font-weight: 600;
        }

        .medication input,
        .medication select {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 15px;
        }

        .timing-options {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }

        .timing-options label {
            background-color: #e0f2fe;
            border: 1px solid #0284c7;
            padding: 6px 10px;
            border-radius: 20px;
            font-size: 14px;
            color: #0369a1;
            cursor: pointer;
            transition: all 0.3s;
        }

        .timing-options input[type="checkbox"] {
            margin-right: 6px;
        }

        .add-btn {
            background-color: #3b82f6;
            color: white;
            padding: 10px 16px;
            border: none;
            border-radius: 8px;
            font-size: 15px;
            cursor: pointer;
            margin-bottom: 20px;
        }

        .add-btn i {
            margin-right: 6px;
        }

        .add-btn:hover {
            background-color: #2563eb;
        }

        .submit-btn {
            width: 100%;
            padding: 14px;
            background-color: #10b981;
            border: none;
            border-radius: 10px;
            font-size: 17px;
            font-weight: bold;
            color: white;
            cursor: pointer;
            transition: background-color 0.3s;
        }

        .submit-btn:hover {
            background-color: #059669;
        }

        .row {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
        }

        .col {
            flex: 1;
            min-width: 250px;
        }
    </style>
</head>
<body>

<h2><i class="fas fa-notes-medical"></i> Prescription Form</h2>
<div class="date-header">Date: <%= date %></div>

<form action="SavePrescriptionServlet" method="post">
    <input type="hidden" name="appointmentId" value="<%= appointmentId %>">
    <input type="hidden" name="patientId" value="<%= patientId %>">

    <div class="med-section" id="med-section">
        <div class="med-card">
            <div class="medication">
                <label><i class="fas fa-utensils"></i> Meal Timings:</label>
                <div class="timing-options">
                    <label><input type="checkbox" name="timing_0[]" value="Before Breakfast">Before Breakfast</label>
                    <label><input type="checkbox" name="timing_0[]" value="After Breakfast">After Breakfast</label>
                    <label><input type="checkbox" name="timing_0[]" value="Before Lunch">Before Lunch</label>
                    <label><input type="checkbox" name="timing_0[]" value="After Lunch">After Lunch</label>
                    <label><input type="checkbox" name="timing_0[]" value="Before Dinner">Before Dinner</label>
                    <label><input type="checkbox" name="timing_0[]" value="After Dinner">After Dinner</label>
                </div>
            </div>
            <div class="row">
                <div class="col medication">
                    <label><i class="fas fa-capsules"></i> Medicine Name:</label>
                    <input type="text" name="medicine[]" placeholder="e.g., Paracetamol">
                </div>
                <div class="col medication">
                    <label><i class="fas fa-prescription-bottle"></i> Dosage:</label>
                    <input type="text" name="dosage[]" placeholder="e.g., 500mg">
                </div>
                <div class="col medication">
                    <label><i class="fas fa-calendar-day"></i> Number of Days:</label>
                    <input type="number" name="days[]" min="1" max="30">
                </div>
            </div>
        </div>
    </div>

    <button type="button" class="add-btn" onclick="addMedicineFields()"><i class="fas fa-plus-circle"></i> Add More</button>
    <button type="submit" class="submit-btn"><i class="fas fa-save"></i> Save Prescription</button>
</form>

<!-- Back to Dashboard button -->
<div style="text-align:center; margin-top: 20px;">
    <a href="DoctorAppointments.jsp" class="submit-btn" style="background-color: #6366f1; display: inline-block; width: auto; padding: 12px 24px; text-decoration: none;">
        <i class="fas fa-arrow-left"></i> Back to Dashboard
    </a>
</div>

<script>
    let medIndex = 1;

    function addMedicineFields() {
        const container = document.getElementById('med-section');
        const html = `
        <div class="med-card">
            <div class="medication">
                <label><i class="fas fa-utensils"></i> Meal Timings:</label>
                <div class="timing-options">
                    <label><input type="checkbox" name="timing_${medIndex}[]" value="Before Breakfast">Before Breakfast</label>
                    <label><input type="checkbox" name="timing_${medIndex}[]" value="After Breakfast">After Breakfast</label>
                    <label><input type="checkbox" name="timing_${medIndex}[]" value="Before Lunch">Before Lunch</label>
                    <label><input type="checkbox" name="timing_${medIndex}[]" value="After Lunch">After Lunch</label>
                    <label><input type="checkbox" name="timing_${medIndex}[]" value="Before Dinner">Before Dinner</label>
                    <label><input type="checkbox" name="timing_${medIndex}[]" value="After Dinner">After Dinner</label>
                </div>
            </div>
            <div class="row">
                <div class="col medication">
                    <label><i class="fas fa-capsules"></i> Medicine Name:</label>
                    <input type="text" name="medicine[]" placeholder="e.g., Paracetamol">
                </div>
                <div class="col medication">
                    <label><i class="fas fa-prescription-bottle"></i> Dosage:</label>
                    <input type="text" name="dosage[]" placeholder="e.g., 500mg">
                </div>
                <div class="col medication">
                    <label><i class="fas fa-calendar-day"></i> Number of Days:</label>
                    <input type="number" name="days[]" min="1" max="30">
                </div>
            </div>
        </div>`;
        container.insertAdjacentHTML('beforeend', html);
        medIndex++;
    }
</script>

</body>
</html>
