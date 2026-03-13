const express = require('express');
const cors = require('cors');
const db = require('./config/db'); 
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

// Import Routes
const registerRoute = require('./auth/authregister')(db);
const loginRoute = require('./auth/authlogin')(db);
const orderRoutes = require('./routes/orderRoutes')(db);

// Use Routes
app.use('/api/auth/register', registerRoute);
app.use('/api/auth/login', loginRoute);
app.use('/api/orders', orderRoutes);

app.get('/', (req, res) => res.send('LaundryLink API is Running!'));

const PORT = process.env.PORT || 5000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`✅ Server is running on port ${PORT}`);
});