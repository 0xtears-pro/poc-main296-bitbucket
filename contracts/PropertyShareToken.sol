// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice ERC20-style fractional shares for one property offering, with pull-based ETH distributions.
/// @dev This is a technical prototype. It does not itself represent legal title to real estate.
contract PropertyShareToken {
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;
    address public immutable manager;

    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    uint256 private constant MAGNITUDE = 2 ** 128;
    uint256 private magnifiedDividendPerShare;
    mapping(address => int256) private magnifiedDividendCorrections;
    mapping(address => uint256) public withdrawnDividends;
    uint256 public totalDividendsDistributed;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event DividendsDistributed(address indexed payer, uint256 amount);
    event DividendClaimed(address indexed account, uint256 amount);

    modifier onlyManager() {
        require(msg.sender == manager, "Only manager");
        _;
    }

    constructor(string memory name_, string memory symbol_, address manager_) {
        require(manager_ != address(0), "Invalid manager");
        name = name_;
        symbol = symbol_;
        manager = manager_;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        require(spender != address(0), "Invalid spender");
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 currentAllowance = allowance[from][msg.sender];
        require(currentAllowance >= amount, "Allowance exceeded");
        if (currentAllowance != type(uint256).max) {
            allowance[from][msg.sender] = currentAllowance - amount;
            emit Approval(from, msg.sender, allowance[from][msg.sender]);
        }
        _transfer(from, to, amount);
        return true;
    }

    function mint(address account, uint256 amount) external onlyManager {
        require(account != address(0), "Invalid account");
        totalSupply += amount;
        balanceOf[account] += amount;
        // New shares are not entitled to distributions made before they existed.
        magnifiedDividendCorrections[account] -= int256(magnifiedDividendPerShare * amount);
        emit Transfer(address(0), account, amount);
    }

    function distribute() external payable onlyManager {
        require(totalSupply > 0, "No shares issued");
        require(msg.value > 0, "No ETH sent");
        magnifiedDividendPerShare += (msg.value * MAGNITUDE) / totalSupply;
        totalDividendsDistributed += msg.value;
        emit DividendsDistributed(msg.sender, msg.value);
    }

    function withdrawableDividendOf(address account) public view returns (uint256) {
        int256 accumulative = int256(magnifiedDividendPerShare * balanceOf[account]) + magnifiedDividendCorrections[account];
        if (accumulative <= 0) return 0;
        uint256 total = uint256(accumulative) / MAGNITUDE;
        return total - withdrawnDividends[account];
    }

    function claimDividend() external {
        uint256 amount = withdrawableDividendOf(msg.sender);
        require(amount > 0, "No dividend available");
        withdrawnDividends[msg.sender] += amount;
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Dividend transfer failed");
        emit DividendClaimed(msg.sender, amount);
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(to != address(0), "Invalid recipient");
        require(balanceOf[from] >= amount, "Insufficient balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        int256 correction = int256(magnifiedDividendPerShare * amount);
        magnifiedDividendCorrections[from] += correction;
        magnifiedDividendCorrections[to] -= correction;
        emit Transfer(from, to, amount);
    }

    receive() external payable {
        revert("Use manager to distribute");
    }
}
