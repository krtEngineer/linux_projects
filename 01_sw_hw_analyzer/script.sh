#!/bin/bash
# Basic Software and Hardware Analyzer
# working for MacOS Sonoma 14.6.1

echo "Platform-----------------"
usr=$(whoami)
machine=$(scutil --get ComputerName)
model=$(sysctl -n hw.model)
serial=$(system_profiler SPHardwareDataType | awk '/Serial/ {print $4}')
echo " User    : $usr"
echo " Machine : $machine"
echo " Model   : $model"
echo " Serial  : $serial"
echo "OS      -----------------"
name=$(sw_vers -productName)
version=$(sw_vers -productVersion)
kernel=$(uname -r)
marketing_name=$(awk '/SOFTWARE LICENSE AGREEMENT FOR macOS/' '/System/Library/CoreServices/Setup Assistant.app/Contents/Resources/en.lproj/OSXSoftwareLicense.rtf' | awk -F 'macOS ' '{print $NF}' | awk '{print substr($0, 0, length($0)-1)}' 2>/dev/null)

if [ -z "$marketing_name" ]; then
    marketing_name="NA"     
fi

echo " Name          : $name"
echo " Version       : $version"
echo " Kernel        : $kernel"
echo " Marketing Name: $marketing_name"
echo "RAM     -----------------"
total_mem=$(sysctl -n hw.memsize)
total_mem_gb=$(echo "scale=2; $total_mem/1024/1024/1024" | bc)

vm_stats=$(vm_stat)
free_pages=$(echo "$vm_stats" | grep "Pages free" | awk '{print $3}' | tr -d '.')
inactive_pages=$(echo "$vm_stats" | grep "Pages inactive" | awk '{print $3}' | tr -d '.')
page_size=$(sysctl -n hw.pagesize)

free_mem_bytes=$(( (free_pages + inactive_pages) * page_size ))
free_mem_mb=$(echo "scale=2; $free_mem_bytes / 1024 / 1024" | bc)

echo " Total      : ${total_mem_gb} GB"
echo " Free mem   : ${free_mem_mb} MB"

echo "DISK    -----------------"
echo "Filesystem Size Used Avail Capacity Mounted on"
df -H /

echo "Display -----------------"

resolution=$(system_profiler SPDisplaysDataType | grep Resolution -m 1 | awk '{print $2 "x" $4}')
gpu=$(system_profiler SPDisplaysDataType | grep "Chipset Model" | cut -d ":" -f2)

echo " Resolution   : $resolution"
echo " GPU          : $gpu"

echo "CPU     -----------------"

arch=$(uname -m)
brand=$(sysctl -n machdep.cpu.brand_string)
cores=$(sysctl -n hw.physicalcpu)
logical=$(sysctl -n hw.logicalcpu)

freq_ghz=$(sysctl -n hw.cpufrequency 2>/dev/null)

if [ -z "$freq_ghz" ]; then
    freq_ghz="N/A (dynamic on Apple Silicon)"
else
    freq_ghz=$(echo "scale=2; $freq_ghz/1000000000" | bc)" GHz"
fi

echo " Architecture  : $arch"
echo " Model         : $brand"
echo " Frequency     : ${freq_ghz} GHz"
echo " Phi Cores     : $cores"
echo " Log Cores     : $logical"

echo "Network -----------------"
local_ip=$(ipconfig getifaddr en0 2>/dev/null)
public_ip_v6=$(curl -6 -s ifconfig.me)
public_ip_v4=$(curl -4 -s ifconfig.me)

echo " Private IP          : $local_ip"
echo " Public IP (IPV4)    : $public_ip_v4"
echo " Public IP (IPV6)    : $public_ip_v6"