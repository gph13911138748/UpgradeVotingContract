// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {ERC20Upgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

/**
 * @title RewardToken
 * @dev 可升级的ERC20代币，用于奖励投票者
 * 只有合约所有者可以铸造新代币
 */
contract RewardToken is Initializable, ERC20Upgradeable, OwnableUpgradeable {
    
    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    /**
     * @dev 初始化函数 - 替代构造函数
     * @param initialOwner 初始所有者地址（通常是VotingContract代理地址）
     */
    function initialize(address initialOwner) external initializer {
        __ERC20_init("VoteReward", "VR");
        __Ownable_init(initialOwner);
    }

    /**
     * @dev 铸造代币
     * @param to 接收代币的地址
     * @param amount 铸造数量（注要考虑18位小数）
     *
     * 只有所有者可以调用此函数
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /**
     * @dev 获取代币的小数位数
     * @return 返回18（标准ERC20精度）
     */
    function decimals() public pure override returns (uint8) {
        return 18;
    }
}
