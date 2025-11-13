// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "../lib/forge-std/src/Test.sol";
import {VotingContract} from "../src/VotingContract.sol";
import {VotingContractV2} from "../src/VotingContractV2.sol";
import {RewardToken} from "../src/RewardToken.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract VotingContractTest is Test {
    VotingContract public votingContract;
    VotingContract public implementation;
    RewardToken public rewardToken;
    ERC1967Proxy public proxy;

    // 声明事件以便在测试中使用（与合约中的事件保持一致）
    event CandidateAdded(
        uint256 indexed candidateId,
        string name,
        address indexed addedBy
    );
    event Voted(address indexed voter, uint256 indexed id, uint256 rewardAmount);

    // 声明自定义错误以便在测试中使用
    error InvalidID(uint256 id);
    error HasVote();

    function setUp() public {
        // 1. 部署实现合约
        implementation = new VotingContract();
        
        // 2. 部署可升级的 RewardToken
        RewardToken rewardTokenImpl = new RewardToken();
        bytes memory rewardTokenInitData = abi.encodeWithSelector(
            RewardToken.initialize.selector,
            address(this)
        );
        ERC1967Proxy rewardTokenProxy = new ERC1967Proxy(
            address(rewardTokenImpl),
            rewardTokenInitData
        );
        rewardToken = RewardToken(address(rewardTokenProxy));
        
        // 3. 准备投票合约初始化数据
        bytes memory initData = abi.encodeWithSelector(
            VotingContract.initialize.selector,
            "test_election",
            address(rewardToken)
        );
        
        // 4. 部署投票合约代理
        proxy = new ERC1967Proxy(address(implementation), initData);
        
        // 5. 将投票合约代理转换为 VotingContract 接口
        votingContract = VotingContract(address(proxy));
        
        // 6. 转移 RewardToken 的所有权给代理合约
        rewardToken.transferOwnership(address(proxy));
    }

    // ========== 原有测试 ==========
    
    function testAddCandidate() public {
        // 验证初始状态
        assertEq(votingContract.candidateCount(), 0);

        // 期望触发事件（检查indexed参数和data）
        vm.expectEmit(true, false, true, true);
        emit CandidateAdded(1, "Alice", address(this));

        // 执行操作
        votingContract.addCandidate("Alice");

        // 验证结果
        assertEq(votingContract.candidateCount(), 1);
    }

    function testEmptyName() public {
        vm.expectRevert("Name cannot be empty");
        votingContract.addCandidate("");
    }

    function testNonOwnerCannotAddCandidate() public {
        address nonOwner = address(0x123);

        vm.expectRevert();
        vm.prank(nonOwner);
        votingContract.addCandidate("Test");
    }

    // 测试无效ID错误
    function testVoteInvalidID() public {
        // 测试ID为0的情况
        vm.expectRevert(abi.encodeWithSelector(InvalidID.selector, 0));
        votingContract.vote(0);

        // 测试超出范围的ID
        vm.expectRevert(abi.encodeWithSelector(InvalidID.selector, 999));
        votingContract.vote(999);
    }

    // 测试CheckCandidate的错误处理
    function testCheckCandidateInvalidID() public {
        vm.expectRevert(abi.encodeWithSelector(InvalidID.selector, 0));
        votingContract.CheckCandidate(0);

        vm.expectRevert(abi.encodeWithSelector(InvalidID.selector, 999));
        votingContract.CheckCandidate(999);
    }

    // ========== 新的奖励系统测试 ==========

    // 测试投票功能和奖励发放
    function testVoteWithReward() public {
        // 先添加候选人
        votingContract.addCandidate("Alice");

        // 记录投票前的代币余额
        uint256 balanceBefore = rewardToken.balanceOf(address(this));
        assertEq(balanceBefore, 0);

        // 投票
        votingContract.vote(1);

        // 验证票数增加
        (, uint256 voteCount) = votingContract.CheckCandidate(1);
        assertEq(voteCount, 1);

        // 验证投票者状态
        assertTrue(votingContract.voters(address(this)));

        // 验证奖励代币余额增加
        uint256 balanceAfter = rewardToken.balanceOf(address(this));
        assertEq(balanceAfter, votingContract.VOTE_REWARD());
        assertEq(balanceAfter, 1 * 10**18); // 1个代币
    }

    // 测试投票事件
    function testVotedEvent() public {
        // 先添加候选人
        votingContract.addCandidate("Bob");

        // 期望触发投票事件
        vm.expectEmit(true, true, false, true);
        emit Voted(address(this), 1, votingContract.VOTE_REWARD());

        // 投票
        votingContract.vote(1);
    }

    // 测试重复投票错误（包含奖励系统）
    function testDoubleVoteWithReward() public {
        // 先添加候选人
        votingContract.addCandidate("Charlie");

        // 第一次投票
        votingContract.vote(1);

        // 验证获得了奖励
        assertEq(rewardToken.balanceOf(address(this)), 1 * 10**18);

        // 第二次投票应该失败
        vm.expectRevert(abi.encodeWithSelector(HasVote.selector));
        votingContract.vote(1);

        // 余额应该保持不变
        assertEq(rewardToken.balanceOf(address(this)), 1 * 10**18);
    }

    // 测试多个投票者的奖励
    function testMultipleVotersRewards() public {
        // 添加候选人
        votingContract.addCandidate("David");

        // 创建多个投票者
        address voter1 = address(0x1);
        address voter2 = address(0x2);
        address voter3 = address(0x3);

        // 投票者1投票
        vm.prank(voter1);
        votingContract.vote(1);
        assertEq(rewardToken.balanceOf(voter1), 1 * 10**18);

        // 投票者2投票
        vm.prank(voter2);
        votingContract.vote(1);
        assertEq(rewardToken.balanceOf(voter2), 1 * 10**18);

        // 投票者3投票
        vm.prank(voter3);
        votingContract.vote(1);
        assertEq(rewardToken.balanceOf(voter3), 1 * 10**18);

        // 验证候选人得票数
        (, uint256 voteCount) = votingContract.CheckCandidate(1);
        assertEq(voteCount, 3);

        // 验证代币总供应量
        assertEq(rewardToken.totalSupply(), 3 * 10**18);
    }

    // ========== 代理和升级测试 ==========

    // 测试代理初始化
    function testProxyInitialization() public {
        assertEq(votingContract.electionName(), "test_election");
        assertEq(address(votingContract.rewardToken()), address(rewardToken));
        assertEq(votingContract.candidateCount(), 0);
        assertEq(votingContract.version(), "1.0.0");
    }

    // 测试升级功能
    function testUpgrade() public {
        // 添加候选人并投票
        votingContract.addCandidate("Alice");
        votingContract.vote(1);
        
        // 记录升级前的状态
        uint256 candidateCountBefore = votingContract.candidateCount();
        (, uint256 voteCountBefore) = votingContract.CheckCandidate(1);
        uint256 tokenBalanceBefore = rewardToken.balanceOf(address(this));
        
        // 部署新的实现合约
        VotingContract newImplementation = new VotingContract();
        
        // 执行升级
        votingContract.upgradeToAndCall(address(newImplementation), "");
        
        // 验证状态保持不变
        assertEq(votingContract.candidateCount(), candidateCountBefore);
        (, uint256 voteCountAfter) = votingContract.CheckCandidate(1);
        assertEq(voteCountAfter, voteCountBefore);
        assertEq(rewardToken.balanceOf(address(this)), tokenBalanceBefore);
    }

    // 测试非owner无法升级
    function testOnlyOwnerCanUpgrade() public {
        VotingContract newImplementation = new VotingContract();
        
        vm.expectRevert();
        vm.prank(address(0x123));
        votingContract.upgradeToAndCall(address(newImplementation), "");
    }

    // 测试升级到 V2
    function testUpgradeToV2() public {
        // 添加候选人和投票以测试状态保持
        votingContract.addCandidate("Alice");
        votingContract.addCandidate("Bob");
        
        votingContract.vote(1);
        
        // 记录升级前状态
        uint256 oldCandidateCount = votingContract.candidateCount();
        (string memory aliceName, uint256 aliceVotes) = votingContract.CheckCandidate(1);
        
        // 部署 V2 实现
        VotingContractV2 newImplementation = new VotingContractV2();
        
        // 准备 V2 初始化数据
        uint256 electionEndTime = block.timestamp + 30 days;
        bytes memory initData = abi.encodeWithSelector(
            VotingContractV2.initializeV2.selector,
            electionEndTime
        );
        
        // 执行升级到 V2
        votingContract.upgradeToAndCall(address(newImplementation), initData);
        
        // 转换为 V2 接口
        VotingContractV2 votingV2 = VotingContractV2(address(proxy));
        
        // 验证升级后状态保持
        assertEq(votingV2.version(), "2.0.0");
        assertEq(votingV2.candidateCount(), oldCandidateCount);
        assertEq(votingV2.electionName(), "test_election");
        
        // 验证候选人数据保持
        (string memory newAliceName, uint256 newAliceVotes) = votingV2.CheckCandidate(1);
        assertEq(newAliceName, aliceName);
        assertEq(newAliceVotes, aliceVotes);
        
        // 验证新功能
        assertEq(uint256(votingV2.electionStatus()), uint256(VotingContractV2.ElectionStatus.Active));
        assertEq(votingV2.electionEndTime(), electionEndTime);
    }

    // 测试 V2 新功能
    function testV2NewFeatures() public {
        // 先升级到 V2
        testUpgradeToV2();
        VotingContractV2 votingV2 = VotingContractV2(address(proxy));
        
        // 测试选举统计
        (uint256 totalVotes, uint256 candidateCount, , , ) = votingV2.getElectionStats();
        assertEq(candidateCount, 2);
        
        // 测试获胜者功能
        (uint256 winnerId, string memory winnerName, uint256 winnerVotes) = votingV2.getWinner();
        assertEq(winnerId, 1);
        assertEq(winnerName, "Alice");
        assertEq(winnerVotes, 1);
        
        // 测试状态管理
        votingV2.setElectionStatus(VotingContractV2.ElectionStatus.Paused);
        assertEq(uint256(votingV2.electionStatus()), uint256(VotingContractV2.ElectionStatus.Paused));
        
        // 测试暂停状态下不能投票
        address voter2 = address(0x456);
        vm.prank(voter2);
        vm.expectRevert(VotingContractV2.ElectionNotActive.selector);
        votingV2.vote(2);
    }

    // ========== 新增升级管理测试 ==========

    // 测试升级提案流程
    function testUpgradeProposal() public {
        // 部署新实现
        VotingContractV2 newImpl = new VotingContractV2();
        
        // 提议升级
        votingContract.proposeUpgrade(address(newImpl));
        
        // 检查提案状态
        (
            address proposedImplementation,
            uint256 proposedAt,
            uint256 executeAfter,
            bool canExecute,
            bool executed,
            bool cancelled
        ) = votingContract.getUpgradeProposalStatus();
        
        assertEq(proposedImplementation, address(newImpl));
        assertEq(proposedAt, block.timestamp);
        assertEq(executeAfter, block.timestamp + 24 hours);
        assertEq(canExecute, false); // 还没到时间
        assertEq(executed, false);
        assertEq(cancelled, false);
    }

    // 测试升级延迟机制
    function testUpgradeDelay() public {
        VotingContractV2 newImpl = new VotingContractV2();
        
        // 提议升级
        votingContract.proposeUpgrade(address(newImpl));
        
        // 立即尝试执行应该失败
        vm.expectRevert(VotingContract.UpgradeDelayNotMet.selector);
        votingContract.executeUpgrade("");
        
        // 时间快进到延迟期后
        vm.warp(block.timestamp + 24 hours + 1);
        
        // 现在应该可以执行
        (, , , bool canExecute, , ) = votingContract.getUpgradeProposalStatus();
        assertTrue(canExecute);
    }

    // 测试取消升级
    function testCancelUpgrade() public {
        VotingContractV2 newImpl = new VotingContractV2();
        
        // 提议升级
        votingContract.proposeUpgrade(address(newImpl));
        
        // 取消升级
        votingContract.cancelUpgrade();
        
        // 检查状态
        (, , , bool canExecute, bool executed, bool cancelled) = votingContract.getUpgradeProposalStatus();
        assertEq(canExecute, false);
        assertEq(executed, false);
        assertEq(cancelled, true);
    }

    // 测试紧急升级
    function testEmergencyUpgrade() public {
        VotingContractV2 newImpl = new VotingContractV2();
        
        // 准备初始化数据
        uint256 electionEndTime = block.timestamp + 30 days;
        bytes memory initData = abi.encodeWithSelector(
            VotingContractV2.initializeV2.selector,
            electionEndTime
        );
        
        // 执行紧急升级
        votingContract.emergencyUpgrade(address(newImpl), initData);
        
        // 验证升级成功
        VotingContractV2 votingV2 = VotingContractV2(address(proxy));
        assertEq(votingV2.version(), "2.0.0");
    }

    // 测试获取实现地址
    function testGetImplementation() public {
        address impl = votingContract.getImplementation();
        assertEq(impl, address(implementation));
    }

    // 测试非 owner 无法提议升级
    function testOnlyOwnerCanProposeUpgrade() public {
        VotingContractV2 newImpl = new VotingContractV2();
        
        vm.prank(address(0x123));
        vm.expectRevert();
        votingContract.proposeUpgrade(address(newImpl));
    }
}