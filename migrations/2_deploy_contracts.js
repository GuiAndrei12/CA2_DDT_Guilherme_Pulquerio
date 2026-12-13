const TaxiBooking = artifacts.require("TaxiBooking");

module.exports = function (deployer) { 
    deployer.deploy(TaxiBooking); 
};