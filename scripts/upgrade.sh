#!/bin/bash

# 升级脚本
echo "🔄 开始升级投票合约..."

# 检查环境变量
if [ -z "$PROXY_ADDRESS" ]; then
    echo "❌ 请设置PROXY_ADDRESS环境变量"
    echo "   export PROXY_ADDRESS=0x你的代理合约地址"
    exit 1
fi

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

# 运行升级脚本
echo "🔧 升级合约..."
forge script script/Upgrade.s.sol --rpc-url http://localhost:8545 --broadcast -vvvv

if [ $? -eq 0 ]; then
    echo "✅ 升级成功！"
else
    echo "❌ 升级失败"
    exit 1
fi