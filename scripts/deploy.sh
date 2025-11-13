#!/bin/bash

# 部署脚本
echo "🚀 开始部署投票合约系统..."

# 检查是否有anvil在运行
if ! pgrep -f "anvil" > /dev/null; then
    echo "❌ 请先启动anvil: anvil"
    exit 1
fi

# 编译合约
echo "📦 编译合约..."
forge build

if [ $? -ne 0 ]; then
    echo "❌ 编译失败"
    exit 1
fi

# 运行部署脚本
echo "🔧 部署合约..."
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast -vvvv

if [ $? -eq 0 ]; then
    echo "✅ 部署成功！"
    echo "📝 请记录代理合约地址，升级时需要用到"
else
    echo "❌ 部署失败"
    exit 1
fi