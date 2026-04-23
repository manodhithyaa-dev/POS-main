const express = require("express")
require("dotenv").config()
const app = express()
const port = process.env.PORT || 3000

app.get("/", (req, res) => {
    res.send("api is running!")
})

app.listen(port, (err) => {
    if (err) throw err
    console.log("server running on port http://127.0.0.1:" + port)
})
