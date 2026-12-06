const jwt=require('jsonwebtoken');
function auth(req,res,next){
 const token=(req.headers.authorization||'').replace(/^Bearer\s+/i,'');
 if(!token)return res.status(401).json({error:{message:'Authentication required'}});
 try{req.user=jwt.verify(token,process.env.JWT_SECRET||'dev-only-secret');next()}
 catch{return res.status(401).json({error:{message:'Invalid or expired token'}})}
}
const allow=(...roles)=>(req,res,next)=>roles.includes(req.user?.role)?next():res.status(403).json({error:{message:'Insufficient permissions'}});
function errorHandler(err,req,res,next){console.error(JSON.stringify({level:'error',requestId:req.id,message:err.message}));res.status(err.status||500).json({error:{message:err.status?err.message:'Internal server error',requestId:req.id}})}
module.exports={auth,allow,errorHandler};
