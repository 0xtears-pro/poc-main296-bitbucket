// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./PropertyShareToken.sol";

/// @notice Creates property share offerings, accepts ETH investments, and routes rental income.
/// @dev Illustrative MVP contract. It does not establish legal ownership or guarantee returns.
contract PropertyInvestmentManager {
    struct Offering {
        address shareToken;
        address payable treasury;
        uint256 pricePerShareWei;
        uint256 maxShares;
        uint256 sharesSold;
        uint256 fundsRaisedWei;
        uint256 fundsWithdrawnWei;
        bool active;
        string propertyReference;
    }

    address public owner;
    uint256 public offeringCount;
    mapping(uint256 => Offering) public offerings;

    event OfferingCreated(uint256 indexed offeringId, address indexed shareToken, string propertyReference, uint256 pricePerShareWei, uint256 maxShares);
    event SharesPurchased(uint256 indexed offeringId, address indexed investor, uint256 shares, uint256 amountWei);
    event FundingWithdrawn(uint256 indexed offeringId, address indexed treasury, uint256 amountWei);
    event RentDistributed(uint256 indexed offeringId, uint256 amountWei);
    event OfferingStatusChanged(uint256 indexed offeringId, bool active);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    function createOffering(
        string calldata propertyReference,
        string calldata tokenName,
        string calldata tokenSymbol,
        address payable treasury,
        uint256 pricePerShareWei,
        uint256 maxShares
    ) external onlyOwner returns (uint256 offeringId, address shareTokenAddress) {
        require(bytes(propertyReference).length > 0, "Missing property reference");
        require(treasury != address(0), "Invalid treasury");
        require(pricePerShareWei > 0 && maxShares > 0, "Invalid offering terms");

        offeringId = ++offeringCount;
        PropertyShareToken shareToken = new PropertyShareToken(tokenName, tokenSymbol, address(this));
        shareTokenAddress = address(shareToken);
        offerings[offeringId] = Offering({
            shareToken: shareTokenAddress,
            treasury: treasury,
            pricePerShareWei: pricePerShareWei,
            maxShares: maxShares,
            sharesSold: 0,
            fundsRaisedWei: 0,
            fundsWithdrawnWei: 0,
            active: true,
            propertyReference: propertyReference
        });
        emit OfferingCreated(offeringId, shareTokenAddress, propertyReference, pricePerShareWei, maxShares);
    }

    /// @notice Buy whole shares; each share is minted with 18 decimal token units.
    function buyShares(uint256 offeringId, uint256 shareCount) external payable {
        Offering storage offering = offerings[offeringId];
        require(offering.shareToken != address(0), "Offering not found");
        require(offering.active, "Offering is closed");
        require(shareCount > 0 && shareCount <= offering.maxShares - offering.sharesSold, "Invalid share count");
        uint256 cost = offering.pricePerShareWei * shareCount;
        require(msg.value == cost, "Send exact investment amount");

        offering.sharesSold += shareCount;
        offering.fundsRaisedWei += cost;
        PropertyShareToken(offering.shareToken).mint(msg.sender, shareCount * 1e18);
        emit SharesPurchased(offeringId, msg.sender, shareCount, cost);
    }

    /// @notice Owner can withdraw collected principal to the offering's configured treasury.
    function withdrawFunding(uint256 offeringId) external onlyOwner {
        Offering storage offering = offerings[offeringId];
        require(offering.shareToken != address(0), "Offering not found");
        require(!offering.active || offering.sharesSold == offering.maxShares, "Offering still open");
        uint256 amount = offering.fundsRaisedWei - offering.fundsWithdrawnWei;
        require(amount > 0, "No funds available");
        offering.fundsWithdrawnWei += amount;
        (bool success, ) = offering.treasury.call{value: amount}("");
        require(success, "Treasury transfer failed");
        emit FundingWithdrawn(offeringId, offering.treasury, amount);
    }

    /// @notice Forward rental income to the share token for pro-rata claims.
    function distributeRent(uint256 offeringId) external payable {
        Offering storage offering = offerings[offeringId];
        require(offering.shareToken != address(0), "Offering not found");
        require(msg.value > 0, "No ETH sent");
        PropertyShareToken(offering.shareToken).distribute{value: msg.value}();
        emit RentDistributed(offeringId, msg.value);
    }

    function setOfferingActive(uint256 offeringId, bool active) external onlyOwner {
        Offering storage offering = offerings[offeringId];
        require(offering.shareToken != address(0), "Offering not found");
        offering.active = active;
        emit OfferingStatusChanged(offeringId, active);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Invalid owner");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    receive() external payable {
        revert("Use buyShares or distributeRent");
    }
}
