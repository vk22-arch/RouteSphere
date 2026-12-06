require('dotenv').config();
const app=require('./app'),{pool}=require('./db');
const server=app.listen(process.env.PORT||4000,()=>console.log(`RouteSphere API listening on ${process.env.PORT||4000}`));
async function shutdown(){server.close(async()=>{await pool.end();process.exit(0)})}
process.on('SIGTERM',shutdown);process.on('SIGINT',shutdown);
