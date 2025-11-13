// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {VotingContract} from "./VotingContract.sol";

/**
 * @title VotingContractV2
 * @dev 投票合约的升级版本，添加了新功能
 */
contract VotingContractV2 is VotingContract {
    // 新增：选举状态
    enum ElectionStatus { Active, Paused, Ended }
    ElectionStatus public electionStatus;
    
    // 新增：选举结束时间
    uint256 public electionEndTime;
    
    // 新增：投票统计
    uint256 public totalVotes;
    
    // 新增事件
    event ElectionStatusChanged(ElectionStatus oldStatus, ElectionStatus newStatus);
    event ElectionEndTimeSet(uint256 endTime);
    
    // 新增错误
    error ElectionNotActive();
    error ElectionEnded();
    error InvalidEndTime();

    // 重写初始化函数以支持新功能
    function initializeV2(uint256 _electionEndTime) external reinitializer(2) {
        if (_electionEndTime <= block.timestamp) {
            revert InvalidEndTime();
        }
        
        electionStatus = ElectionStatus.Active;
        electionEndTime = _electionEndTime;
        totalVotes = 0;
        
        emit ElectionEndTimeSet(_electionEndTime);
    }

    // 新增：设置选举状态
    function setElectionStatus(ElectionStatus _status) external onlyOwner {
        ElectionStatus oldStatus = electionStatus;
        electionStatus = _status;
        emit ElectionStatusChanged(oldStatus, _status);
    }

    // 新增：延长选举时间
    function extendElection(uint256 _newEndTime) external onlyOwner {
        if (_newEndTime <= electionEndTime) {
            revert InvalidEndTime();
        }
        
        electionEndTime = _newEndTime;
        emit ElectionEndTimeSet(_newEndTime);
    }

    // 重写投票函数，添加状态检查
    function vote(uint256 id) external override {
        // 检查选举状态
        if (electionStatus != ElectionStatus.Active) {
            revert ElectionNotActive();
        }
        
        // 检查选举是否结束
        if (block.timestamp >= electionEndTime) {
            revert ElectionEnded();
        }
        
        // 执行投票逻辑（复制父合约逻辑）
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
        
        // 更新总投票数
        totalVotes++;
    }

    // 新增：获取选举统计信息
    function getElectionStats() external view returns (
        uint256 _totalVotes,
        uint256 _candidateCount,
        ElectionStatus _status,
        uint256 _endTime,
        uint256 _timeRemaining
    ) {
        _totalVotes = totalVotes;
        _candidateCount = candidateCount;
        _status = electionStatus;
        _endTime = electionEndTime;
        _timeRemaining = electionEndTime > block.timestamp ? 
            electionEndTime - block.timestamp : 0;
    }

    // 新增：获取获胜者
    function getWinner() external view returns (uint256 winnerId, string memory winnerName, uint256 winnerVotes) {
        require(candidateCount > 0, "No candidates");
        
        uint256 maxVotes = 0;
        uint256 winner = 0;
        
        for (uint256 i = 1; i <= candidateCount; i++) {
            if (candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                winner = i;
            }
        }
        
        return (winner, candidates[winner].name, candidates[winner].voteCount);
    }

    // 更新版本号
    function version() external pure override returns (string memory) {
        return "2.0.0";
    }
}