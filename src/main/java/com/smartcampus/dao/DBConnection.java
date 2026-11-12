package com.smartcampus.dao;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    private static final String URL =
            "jdbc:mysql://localhost:3306/smart_campus";

    private static final String USER = "root";

    private static final String PASSWORD =
            System.getenv("SMARTCAMPUS_DB_PASSWORD");


    public static Connection getConnection() {

        Connection con = null;

        try {

            if (PASSWORD == null || PASSWORD.isEmpty()) {

                throw new IllegalStateException(
                    "SMARTCAMPUS_DB_PASSWORD environment variable is not set."
                );
            }

            Class.forName("com.mysql.cj.jdbc.Driver");

            con = DriverManager.getConnection(
                    URL,
                    USER,
                    PASSWORD
            );

            System.out.println(
                    "Database Connected Successfully!"
            );

        } catch (Exception e) {

            e.printStackTrace();
        }

        return con;
    }
}