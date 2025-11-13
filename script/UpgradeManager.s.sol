// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Script, console} from "forge-std/Script.sol";
import {VotingContract} from "../src/VotingContract.sol";
import {VotingContractV2} from "../src/VotingContractV2.sol";

/**
 * @title UpgradeManager Script
 * @dev 管理合约升级的完整流程
 */
contract UpgradeManagerScript is Script {
    
    /**
     * @dev 提议升级到 V2
     */
    function proposeUpgradeToV2() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        
        vm.startBroadcast(deployerPrivateKey);

        // 1. 部署新的 V2 实现
        VotingContractV2 newImplementation = new VotingContractV2();
        console.log("VotingContractV2 implementation deployed at:", address(newImplementation));

        // 2. 获取代理合约实例
        VotingContract proxy = VotingContract(proxyAddress);
        
        // 3. 提议升级
        proxy.proposeUpgrade(address(newImplementation));
        console.log("Upgrade proposed to V2");
        
        // 4. 显示升级状态
        (
            address proposedImplementation,
            uint256 proposedAt,
            uint256 executeAfter,
            bool canExecute,
            bool executed,
            bool cancelled
        ) = proxy.getUpgradeProposalStatus();
        
        console.log("Upgrade Proposal Status:");
        console.log("  Proposed Implementation:", proposedImplementation);
        console.log("  Proposed At:", proposedAt);
        console.log("  Execute After:", executeAfter);
        console.log("  Can Execute:", canExecute);
        console.log("  Executed:", executed);
        console.log("  Cancelled:", cancelled);

        vm.stopBroadcast();
    }

    /**
     * @dev 执行升级到 V2
     */
    function executeUpgradeToV2() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        
        vm.startBroadcast(deployerPrivateKey);

        // 1. 获取代理合约实例
        VotingContract proxy = VotingContract(proxyAddress);
        
        // 2. 检查升级状态
        (
            address proposedImplementation,
            uint256 proposedAt,
            uint256 executeAfter,
            bool canExecute,
            bool executed,
            bool cancelled
        ) = proxy.getUpgradeProposalStatus();
        
        console.log("Current Upgrade Status:");
        console.log("  Can Execute:", canExecute);
        console.log("  Time remaining:", executeAfter > block.timestamp ? executeAfter - block.timestamp : 0);
        
        require(canExecute, "Cannot execute upgrade yet");
        
        // 3. 准备 V2 初始化数据
        uint256 electionEndTime = block.timestamp + 30 days;
        bytes memory initData = abi.encodeWithSelector(
            VotingContractV2.initializeV2.selector,
            electionEndTime
        );
        
        // 4. 执行升级
        proxy.executeUpgrade(initData);
        console.log("Upgrade executed successfully!");
        
        // 5. 验证升级
        VotingContractV2 proxyV2 = VotingContractV2(proxyAddress);
        console.log("New version:", proxyV2.version());
        console.log("Election status:", uint256(proxyV2.electionStatus()));

        vm.stopBroadcast();
    }

    /**
     * @dev 取消升级提案
     */
    function cancelUpgrade() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        
        vm.startBroadcast(deployerPrivateKey);

        VotingContract proxy = VotingContract(proxyAddress);
        proxy.cancelUpgrade();
        console.log("Upgrade proposal cancelled");

        vm.stopBroadcast();
    }

    /**
     * @dev 紧急升级（跳过延迟）
     */
    function emergencyUpgradeToV2() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        
        vm.startBroadcast(deployerPrivateKey);

        // 1. 部署新实现
        VotingContractV2 newImplementation = new VotingContractV2();
        console.log("Emergency V2 implementation deployed at:", address(newImplementation));

        // 2. 准备初始化数据
        uint256 electionEndTime = block.timestamp + 30 days;
        bytes memory initData = abi.encodeWithSelector(
            VotingContractV2.initializeV2.selector,
            electionEndTime
        );

        // 3. 执行紧急升级
        VotingContract proxy = VotingContract(proxyAddress);
        proxy.emergencyUpgrade(address(newImplementation), initData);
        console.log("Emergency upgrade executed!");

        // 4. 验证
        VotingContractV2 proxyV2 = VotingContractV2(proxyAddress);
        console.log("New version:", proxyV2.version());

        vm.stopBroadcast();
    }

    /**
     * @dev 查看升级状态
     */
    function checkUpgradeStatus() external view {
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        VotingContract proxy = VotingContract(proxyAddress);
        
        (
            address proposedImplementation,
            uint256 proposedAt,
            uint256 executeAfter,
            bool canExecute,
            bool executed,
            bool cancelled
        ) = proxy.getUpgradeProposalStatus();
        
        console.log("=== Upgrade Status ===");
        console.log("Current Implementation:", proxy.getImplementation());
        console.log("Current Version:", proxy.version());
        console.log("");
        console.log("Proposed Implementation:", proposedImplementation);
        console.log("Proposed At:", proposedAt);
        console.log("Execute After:", executeAfter);
        console.log("Can Execute:", canExecute);
        console.log("Executed:", executed);
        console.log("Cancelled:", cancelled);
        
        if (executeAfter > block.timestamp && !executed && !cancelled) {
            console.log("Time remaining:", executeAfter - block.timestamp, "seconds");
        }
    }
}