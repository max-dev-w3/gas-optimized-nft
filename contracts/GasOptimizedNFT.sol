// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

error SaleInactive();
error InvalidQuantity();
error MaxSupplyExceeded();
error InsufficientPayment();
error ZeroAddress();
error TokenDoesNotExist();
error NotOwnerOrApproved();

contract GasOptimizedNFT {
    string public name = "Gas Optimized NFT";
    string public symbol = "GONFT";

    // Single 256-bit storage slot for sale state
    struct SaleConfig {
        uint64 totalSupply;
        uint64 maxSupply;
        uint96 mintPrice;
        bool saleActive;
    }

    SaleConfig public config;
    address public owner;

    mapping(uint256 => address) private _owners;
    mapping(address => uint256) private _balances;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    constructor() {
        owner = msg.sender;
        config = SaleConfig(0, 10000, 0.01 ether, true);
    }

    function totalSupply() external view returns (uint256) {
        return config.totalSupply;
    }

    function balanceOf(address account) external view returns (uint256) {
        if (account == address(0)) revert ZeroAddress();
        return _balances[account];
    }

    function ownerOf(uint256 tokenId) public view returns (address) {
        if (tokenId == 0 || tokenId > config.totalSupply) revert TokenDoesNotExist();
        for (uint256 curr = tokenId; curr > 0; ) {
            address addr = _owners[curr];
            if (addr != address(0)) return addr;
            unchecked { --curr; } } revert TokenDoesNotExist(); {
        }
    }

    function mintBatch(uint256 quantity) external payable {
        SaleConfig memory cfg = config;
        if (!cfg.saleActive) revert SaleInactive();
        if (quantity == 0 || quantity > 20) revert InvalidQuantity();

        uint256 startId = cfg.totalSupply + 1;
        uint256 newSupply = cfg.totalSupply + quantity;
        if (newSupply > cfg.maxSupply) revert MaxSupplyExceeded();
        if (msg.value < uint256(cfg.mintPrice) * quantity) revert InsufficientPayment();

        // Single storage write for supply, ownership root, and balance
        config.totalSupply = uint64(newSupply);
        _owners[startId] = msg.sender;
        unchecked {
            _balances[msg.sender] += quantity;
        }

        for (uint256 id = startId; id <= newSupply; ) {
            emit Transfer(address(0), msg.sender, id);
            unchecked { ++id; }
        }
    }
}