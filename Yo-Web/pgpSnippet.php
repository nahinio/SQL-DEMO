<html>
<head>
</head>
<body>
    <form action="" method="POST">
        Attendees : <input type="number" name="input1"> <br><br>
        Seat Capacity : <input type="number" name="input2"> <br><br>
        Ticket Price : <input type="number" name="input3"> <br><br>

        <button name="submit">Submit</button>
    </form>

    <?php
        if (isset($_POST['submit'])) {

            $attendees = (int)$_POST['input1'];
            $capacity = (int)$_POST['input2'];
            $ticketPrice = (int)$_POST['input3'];

            $totalScreens = ceil($attendees / $capacity);
            $totalSeats = $totalScreens * $capacity;
            $emptySeats = $totalSeats - $attendees;
            $wastedMoney = $emptySeats * $ticketPrice;

            echo "Total Screens : " . $totalScreens . "<br>";
            echo "Empty Seats : " . $emptySeats . "<br>";
            echo "Wasted Money : " . $wastedMoney . "<br>";
        }
    ?>
</body>
</html>