const express = require('express');
const router = express.Router();

module.exports = (db) => {
    // CREATE: Mag-book ng laundry
    router.post('/add', (req, res) => {
        const { user_id, shop_id, service_type, weight } = req.body;
        const sql = "INSERT INTO orders (user_id, shop_id, service_name, weight, status) VALUES (?, ?, ?, ?, 'Pending')";
        db.query(sql, [user_id, shop_id, service_type, weight], (err, result) => {
            if (err) return res.status(500).json({ error: err.message });
            res.status(201).json({ message: "Order placed!", orderId: result.insertId });
        });
    });

    // READ: Kunin ang orders ng user
    router.get('/:userId', (req, res) => {
        const sql = "SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC";
        db.query(sql, [req.params.userId], (err, results) => {
            if (err) return res.status(500).json({ error: err.message });
            res.json(results);
        });
    });

    // UPDATE: Baguhin ang service_name o weight
    router.put('/update/:id', (req, res) => {
        const { service_name, weight } = req.body;
        const sql = "UPDATE orders SET service_name = ?, weight = ? WHERE id = ?";
        db.query(sql, [service_name, weight, req.params.id], (err, result) => {
            if (err) return res.status(500).json({ error: err.message });
            res.json({ message: "Order updated successfully!" });
        });
    });

    // DELETE: I-cancel ang booking
    router.delete('/cancel/:id', (req, res) => {
        const sql = "DELETE FROM orders WHERE id = ?";
        db.query(sql, [req.params.id], (err, result) => {
            if (err) return res.status(500).json({ error: err.message });
            res.json({ message: "Order cancelled" });
        });
    });

    return router;
};