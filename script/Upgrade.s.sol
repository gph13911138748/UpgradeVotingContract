// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Script, console} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {VotingContract} from "../src/VotingContract.sol";
import {VotingContractV2} from "../src/VotingContractV2.sol";

/**
 * @title Upgrade Script
 * @dev 升级投票合约到 V2 版本，使用代理合约+ABI调用的方式
 */
contract UpgradeScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");

        vm.startBroadcast(deployerPrivateKey);

        // 1. 部署新的实现合约 V2
        VotingContractV2 newImplementation = new VotingContractV2();
        console.log(
            "VotingContractV2 implementation deployed at:",
            address(newImplementation)
        );

        // 2. 通过代理合约获取当前状态（升级前）
        VotingContract currentProxy = VotingContract(proxyAddress);
        console.log("Before upgrade:");
        console.log("  Version:", currentProxy.version());
        console.log("  Election name:", currentProxy.electionName());
        console.log("  Candidate count:", currentProxy.candidateCount());

        // 3. 准备 V2 初始化数据（选举结束时间设为 30 天后）
        uint256 electionEndTime = block.timestamp + 30 days;
        bytes memory initData = abi.encodeWithSelector(
            VotingContractV2.initializeV2.selector,
            electionEndTime
        );

        // 4. 通过ABI调用的方式执行升级
        // 调用代理合约的 upgradeToAndCall 函数
        (bool success, ) = proxyAddress.call(
            abi.encodeWithSignature(
                "upgradeToAndCall(address,bytes)",
                address(newImplementation),
                initData
            )
        );
        
        require(success, "Upgrade failed");
        console.log("Upgrade completed successfully!");

        // 5. 验证升级后的状态
        VotingContractV2 upgradedProxy = VotingContractV2(proxyAddress);
        console.log("After upgrade:");
        console.log("  Version:", upgradedProxy.version());
        console.log("  Election status:", uint256(upgradedProxy.electionStatus()));
        console.log("  Election end time:", upgradedProxy.electionEndTime());
        console.log("  Total votes:", upgradedProxy.totalVotes());

        vm.stopBroadcast();
    }
}
