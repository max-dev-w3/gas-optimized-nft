// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract StandardNFT is ERC721, Ownable {
    uint256 public totalSupply;
    uint256 public maxSupply = 10000;
    uint256 public mintPrice = 0.01 ether;
    bool public saleActive = true;

    constructor() ERC721("Standard NFT", "SNFT") Ownable(msg.sender) {}

    function mintBatch(uint256 quantity) external payable {
        require(saleActive, "Sale is not active");
        require(quantity > 0 && quantity <= 20, "Invalid mint quantity");
        require(totalSupply + quantity <= maxSupply, "Max supply exceeded");
        require(msg.value >= mintPrice * quantity, "Insufficient ETH sent");
        for (uint256 i = 0; i < quantity; i++) {
            totalSupply++;
            _mint(msg.sender, totalSupply);
        }
    }
}