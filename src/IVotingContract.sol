// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {RewardToken} from "./RewardToken.sol";

/**
 * @title IVotingContract
 * @dev 投票合约的接口定义，确保所有版本的实现合约都遵循相同的API
 */
interface IVotingContract {
    // ========== 结构体定义 ==========
    struct Candidate {
        uint256 id;
        string name;
        uint256 voteCount;
    }

    // ========== 事件定义 ==========
    event CandidateAdded(uint256 indexed candidateId, string name, address indexed addedBy);
    event Voted(address indexed voter, uint256 indexed id, uint256 rewardAmount);

    // ========== 错误定义 ==========
    error InvalidID(uint256 id);
    error HasVote();

    // ========== 初始化函数 ==========
    function initialize(string memory _electionName, address _rewardTokenAddress) external;

    // ========== 管理员函数 ==========
    function addCandidate(string calldata _name) external;

    // ========== 投票函数 ==========
    function vote(uint256 id) external;

    // ========== 查询函数 ==========
    function CheckCandidate(uint256 id) external view returns (string memory, uint256);
    function candidateCount() external view returns (uint256);
    function electionName() external view returns (string memory);
    function rewardToken() external view returns (RewardToken);
    function voters(address voter) external view returns (bool);
    function VOTE_REWARD() external view returns (uint256);
}
