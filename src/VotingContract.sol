// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {RewardToken} from "./RewardToken.sol";
import {IVotingContract} from "./IVotingContract.sol";
import {
    Initializable
} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {
    OwnableUpgradeable
} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {
    UUPSUpgradeable
} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {
    ERC1967Utils
} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Utils.sol";

/**
 * @title VotingContract
 * @dev 一个可升级的选举投票智能合约，集成ERC20奖励代币
 */
contract VotingContract is
    Initializable,
    OwnableUpgradeable,
    UUPSUpgradeable,
    IVotingContract
{
    // 选举名称
    string public electionName;

    // 候选人总数
    uint256 public candidateCount;

    // 奖励代币合约实例
    RewardToken public rewardToken;

    // 每次投票的奖励数量（1个代币 = 1 * 10^18 wei）
    uint256 public constant VOTE_REWARD = 1 * 10 ** 18;

    // 存储候选人信息的映射 (ID => 候选人信息)
    mapping(uint256 => Candidate) public candidates;
    mapping(address => bool) public voters;

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    // 初始化函数 - 替代构造函数
    function initialize(
        string memory _electionName,
        address _rewardTokenAddress
    ) external initializer {
        __Ownable_init(msg.sender);

        electionName = _electionName;
        candidateCount = 0;
        rewardToken = RewardToken(_rewardTokenAddress);
    }

    function addCandidate(string calldata _name) external onlyOwner {
        // 检查名字不为空
        require(bytes(_name).length > 0, "Name cannot be empty");

        candidateCount++;
        Candidate memory candidate = Candidate({
            id: candidateCount,
            name: _name,
            voteCount: 0
        });
        candidates[candidateCount] = candidate;
        emit CandidateAdded(candidateCount, _name, msg.sender);
    }

    function CheckCandidate(
        uint256 id
    ) public view returns (string memory, uint256) {
        if (id == 0 || id > candidateCount) {
            revert InvalidID({id: id});
        }

        return (candidates[id].name, candidates[id].voteCount);
    }

    function vote(uint256 id) external virtual {
        if (id == 0 || id > candidateCount) {
            revert InvalidID({id: id});
        }

        if (voters[msg.sender] == true) {
            revert HasVote();
        }

        voters[msg.sender] = true;
        candidates[id].voteCount++;

        rewardToken.mint(msg.sender, VOTE_REWARD);
        emit Voted(msg.sender, id, VOTE_REWARD);
    }

    // ========== 升级相关功能 ==========

    // 升级事件
    event UpgradeProposed(
        address indexed newImplementation,
        address indexed proposer
    );
    event UpgradeExecuted(
        address indexed oldImplementation,
        address indexed newImplementation
    );
    event UpgradeCancelled(address indexed proposedImplementation);

    // 升级提案状态
    struct UpgradeProposal {
        address newImplementation;
        uint256 proposedAt;
        bool executed;
        bool cancelled;
    }

    // 当前升级提案
    UpgradeProposal public currentUpgradeProposal;

    // 升级延迟时间（24小时）
    uint256 public constant UPGRADE_DELAY = 24 hours;

    // 升级错误
    error NoUpgradeProposed();
    error UpgradeDelayNotMet();
    error UpgradeAlreadyExecuted();
    error UpgradeAlreadyCancelled();
    error InvalidImplementation();

    /**
     * @dev 提议升级到新实现
     * @param newImplementation 新实现合约地址
     */
    function proposeUpgrade(address newImplementation) external onlyOwner {
        require(
            newImplementation != address(0),
            "Invalid implementation address"
        );
        require(newImplementation != address(this), "Cannot upgrade to self");

        // 取消之前的提案（如果存在）
        if (
            currentUpgradeProposal.newImplementation != address(0) &&
            !currentUpgradeProposal.executed &&
            !currentUpgradeProposal.cancelled
        ) {
            currentUpgradeProposal.cancelled = true;
            emit UpgradeCancelled(currentUpgradeProposal.newImplementation);
        }

        // 创建新提案
        currentUpgradeProposal = UpgradeProposal({
            newImplementation: newImplementation,
            proposedAt: block.timestamp,
            executed: false,
            cancelled: false
        });

        emit UpgradeProposed(newImplementation, msg.sender);
    }

    /**
     * @dev 执行升级（需要等待延迟时间）
     * @param data 升级时调用的数据（可选）
     */
    function executeUpgrade(bytes calldata data) external onlyOwner {
        if (currentUpgradeProposal.newImplementation == address(0)) {
            revert NoUpgradeProposed();
        }

        if (currentUpgradeProposal.executed) {
            revert UpgradeAlreadyExecuted();
        }

        if (currentUpgradeProposal.cancelled) {
            revert UpgradeAlreadyCancelled();
        }

        if (
            block.timestamp < currentUpgradeProposal.proposedAt + UPGRADE_DELAY
        ) {
            revert UpgradeDelayNotMet();
        }

        address oldImplementation = _getImplementation();
        address newImplementation = currentUpgradeProposal.newImplementation;

        // 标记为已执行
        currentUpgradeProposal.executed = true;

        // 执行升级
        upgradeToAndCall(newImplementation, data);

        emit UpgradeExecuted(oldImplementation, newImplementation);
    }

    /**
     * @dev 取消当前升级提案
     */
    function cancelUpgrade() external onlyOwner {
        if (currentUpgradeProposal.newImplementation == address(0)) {
            revert NoUpgradeProposed();
        }

        if (currentUpgradeProposal.executed) {
            revert UpgradeAlreadyExecuted();
        }

        if (currentUpgradeProposal.cancelled) {
            revert UpgradeAlreadyCancelled();
        }

        currentUpgradeProposal.cancelled = true;
        emit UpgradeCancelled(currentUpgradeProposal.newImplementation);
    }

    /**
     * @dev 获取当前实现合约地址
     */
    function getImplementation() external view returns (address) {
        return _getImplementation();
    }

    /**
     * @dev 内部函数：获取实现地址
     */
    function _getImplementation() internal view returns (address) {
        return ERC1967Utils.getImplementation();
    }

    /**
     * @dev 检查升级提案状态
     */
    function getUpgradeProposalStatus()
        external
        view
        returns (
            address proposedImplementation,
            uint256 proposedAt,
            uint256 executeAfter,
            bool canExecute,
            bool executed,
            bool cancelled
        )
    {
        UpgradeProposal memory proposal = currentUpgradeProposal;

        proposedImplementation = proposal.newImplementation;
        proposedAt = proposal.proposedAt;
        executeAfter = proposal.proposedAt + UPGRADE_DELAY;
        canExecute =
            !proposal.executed &&
            !proposal.cancelled &&
            block.timestamp >= executeAfter &&
            proposal.newImplementation != address(0);
        executed = proposal.executed;
        cancelled = proposal.cancelled;
    }

    /**
     * @dev 紧急升级（仅在紧急情况下使用，跳过延迟）
     * @param newImplementation 新实现地址
     * @param data 升级调用数据
     */
    function emergencyUpgrade(
        address newImplementation,
        bytes calldata data
    ) external onlyOwner {
        require(newImplementation != address(0), "Invalid implementation");

        address oldImplementation = _getImplementation();

        upgradeToAndCall(newImplementation, data);

        emit UpgradeExecuted(oldImplementation, newImplementation);
    }

    // 升级授权函数 - 只有owner可以升级
    function _authorizeUpgrade(
        address newImplementation
    ) internal override onlyOwner {
        // 基础验证
        require(newImplementation != address(0), "Invalid implementation");
        require(newImplementation != address(this), "Cannot upgrade to self");

        // 这里可以添加更多升级前的验证逻辑
        // 例如：检查新实现是否兼容、是否通过审计等
    }

    // 版本查询函数
    function version() external pure virtual returns (string memory) {
        return "1.0.0";
    }
}
