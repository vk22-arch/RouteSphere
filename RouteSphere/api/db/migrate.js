require('dotenv').config();
const fs=require('fs'), path=require('path'), {Pool}=require('pg');
(async()=>{const p=new Pool({connectionString:process.env.DATABASE_URL});try{await p.query(fs.readFileSync(path.join(__dirname,'schema.sql'),'utf8'));console.log('Schema ready')}finally{await p.end()}})().catch(e=>{console.error(e.message);process.exit(1)});
