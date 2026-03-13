const token = jwt.sign(
  { 
    id: user.id, 
    fullname: user.fullname, 
    mobile_number: user.mobile_number, 
    address: user.address              
  }, 
  'your_secret_key', 
  { expiresIn: '1h' }
);