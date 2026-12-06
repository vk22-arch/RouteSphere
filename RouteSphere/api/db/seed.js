require('dotenv').config();
const {Pool}=require('pg'), bcrypt=require('bcryptjs'), {randomUUID}=require('crypto');
(async()=>{const p=new Pool({connectionString:process.env.DATABASE_URL});try{
 const hash=await bcrypt.hash('RouteSphere123!',10);
 const users=[['RouteSphere Admin','admin@routesphere.local','admin'],['Dispatcher Demo','dispatcher@routesphere.local','dispatcher'],['Driver Demo','driver@routesphere.local','driver'],['Customer Demo','customer@routesphere.local','customer']];
 for(const [name,email,role] of users) await p.query('INSERT INTO users(name,email,password_hash,role) VALUES($1,$2,$3,$4) ON CONFLICT(email) DO NOTHING',[name,email,hash,role]);
 const u=await p.query("SELECT id FROM users WHERE email='driver@routesphere.local'");
 await p.query("INSERT INTO drivers(user_id,name,phone,license_number) VALUES($1,'Alex Morgan','9000000001','TN-DRV-001') ON CONFLICT(license_number) DO NOTHING",[u.rows[0].id]);
 await p.query("INSERT INTO vehicles(registration,model,capacity_kg) VALUES('TN 01 AB 1234','Tata Ace',1200),('TN 02 CD 5678','Ashok Leyland Dost',1500) ON CONFLICT(registration) DO NOTHING");
 const d=await p.query("SELECT id FROM drivers LIMIT 1"), v=await p.query("SELECT id FROM vehicles LIMIT 1");
 await p.query("INSERT INTO shipments(tracking_number,customer_name,customer_email,origin,destination,weight_kg,status,expected_delivery,driver_id,vehicle_id) VALUES('RS-10001','Priya Kumar','customer@routesphere.local','Madurai Warehouse','Chennai, Tamil Nadu',12.5,'in_transit',now()+interval '1 day',$1,$2) ON CONFLICT(tracking_number) DO NOTHING",[d.rows[0].id,v.rows[0].id]);
 console.log('Demo data ready. Password: RouteSphere123!');
}finally{await p.end()}})().catch(e=>{console.error(e.message);process.exit(1)});
