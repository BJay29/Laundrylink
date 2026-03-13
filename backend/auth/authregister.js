const express = require('express');
const router = express.Router();
const bcrypt = require('bcryptjs');
const mysql = require('mysql2');

// Kailangan nating i-access ang DB (ito ay depende kung saan mo inexport ang db connection)
// Pero sa setup na ito, tatanggapin natin ang 'db' mula sa main file o i-import dito.
module.exports = (db) => {
    router.post('/', async (req, res) => {
        const { fullname, email, password, mobile_number, address } = req.body;

        try {
            const hashedPassword = await bcrypt.hash(password, 10);
            const sql = "INSERT INTO users (fullname, email, password, mobile_number, address) VALUES (?, ?, ?, ?, ?)";
            
            db.query(sql, [fullname, email, hashedPassword, mobile_number, address], (err, result) => {
                if (err) {
                    console.error("❌ SQL Error:", err);
                    if (err.code === 'ER_DUP_ENTRY') {
                        return res.status(400).json({ message: "Email already exists" });
                    }
                    return res.status(500).json({ message: "Database error" });
                }
                res.status(201).json({ message: "User registered successfully!" });
            });
        } catch (error) {
            res.status(500).json({ message: "Server error" });
        }
    });
    return router;
};