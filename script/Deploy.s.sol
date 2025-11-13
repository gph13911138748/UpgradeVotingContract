// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Script, console} from "forge-std/Script.sol";
import {
    ERC1967Proxy
} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {VotingContract} from "../src/VotingContract.sol";
import {RewardToken} from "../src/RewardToken.sol";

/**
 * @title Deploy Script
 * @dev 部署可升级的投票合约系统
 */
contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // 1. 部署奖励代币实现合约
        RewardToken rewardTokenImpl = new RewardToken();
        console.log(
            "RewardToken implementation deployed at:",
            address(rewardTokenImpl)
        );

        // 2. 部署奖励代币代理合约
        address deployer = vm.addr(deployerPrivateKey);
        bytes memory rewardTokenInitData = abi.encodeWithSelector(
            RewardToken.initialize.selector,
            deployer // 设置实际的部署者为所有者
        );

        ERC1967Proxy rewardTokenProxy = new ERC1967Proxy(
            address(rewardTokenImpl),
            rewardTokenInitData
        );
        RewardToken rewardToken = RewardToken(address(rewardTokenProxy));
        console.log("RewardToken proxy deployed at:", address(rewardToken));

        // 3. 部署投票合约实现
        VotingContract implementation = new VotingContract();
        console.log(
            "VotingContract implementation deployed at:",
            address(implementation)
        );

        // 4. 准备投票合约初始化数据
        bytes memory initData = abi.encodeWithSelector(
            VotingContract.initialize.selector,
            "2024 Presidential Election",
            address(rewardToken)
        );

        // 5. 部署投票合约代理
        ERC1967Proxy proxy = new ERC1967Proxy(
            address(implementation),
            initData
        );
        console.log("Proxy deployed at:", address(proxy));

        // 6. 转移奖励代币的所有权给投票合约代理
        rewardToken.transferOwnership(address(proxy));
        console.log("Ownership transferred to proxy");

        // 7. 验证部署
        VotingContract votingContract = VotingContract(address(proxy));
        console.log("Election name:", votingContract.electionName());
        console.log("Version:", votingContract.version());

        vm.stopBroadcast();
    }
}
