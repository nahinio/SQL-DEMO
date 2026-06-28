<?php
    $server = "localhost";
    $user = "root";
    $password = "";
    $dbname = "campus_library";
    $port = 3306;

    $conn = new mysqli($server, $user, $password, $dbname, $port);

    if ($conn->connect_error) {
        die("Connection failed: " . $conn->connect_error);
    }

    $query1 = "select CategoryName, sum(Revenue) as total_rev
    from sales_data group by CategoryName;";

    $store = $conn->query($query1);

    while ($show = $store->fetch_assoc())
    {
        echo $show['CategoryName'] . " " . $show['total_rev'] . "<br>";
    }

?>
