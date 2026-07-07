const express = require("express")
const mongoose = require("mongoose");
const bodyParser = require('body-parser');
const user_route = require("./Routes/user_route.js");
const test_route = require("./Routes/test_route.js");
const map_route = require ("./Routes/map_route.js")
const cors = require('cors');
const dotenv = require("dotenv");
dotenv.config();

const app = express();
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({extended: false}));
//app.use(express.urlencoded({extended: false}));

const uri = process.env.MONGODB_URI;
const port = process.env.PORT || 3001;


app.get("/",(req,res)=>{
    res.send("Welcome from your Local server")
})

// Health endpoint used by Docker healthchecks, load balancers and monitoring scripts
app.get("/health", (req, res) => {
    const dbState = mongoose.connection.readyState; // 1 = connected
    const healthy = dbState === 1;
    res.status(healthy ? 200 : 503).json({
        status: healthy ? "ok" : "degraded",
        database: healthy ? "connected" : "disconnected",
        uptime: process.uptime(),
        timestamp: new Date().toISOString()
    });
});

app.use("/", user_route);
app.use("/", map_route);
app.use("/",test_route);

mongoose.connect(uri).then(() => {
    console.log('MongoDb DATABASE CONNECTED')
}).catch(err => {
    console.error('MongoDb CONNECTION FAILED:', err.message)
});


app.listen(port,()=>{
    console.log(`SERVER IS RUNNING ON PORT ${port}`)
})