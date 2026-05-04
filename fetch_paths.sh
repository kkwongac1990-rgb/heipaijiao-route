#!/bin/bash
AMAP_KEY="51d1925ff6a58b871c71a2160b193690"

waypoints=(
  "114.808745,22.809759:0-海角灯塔"
  "114.808000,22.770000:1-湿地公园"
  "114.757481,22.685888:2-巽寮湾风景区"
  "114.756962,22.588555:3-碧甲湾赶海公园"
  "114.872458,22.602305:4-双月湾"
  "114.893850,22.572312:5-情人堤"
  "114.897165,22.557592:6-大星山观景台"
  "114.923644,22.628916:7-情人岛"
  "114.957905,22.666128:8-黑排角"
  "114.950000,22.680000:9-黑牌脚"
  "114.972402,22.679964:10-湾仔村"
)

echo "开始串行规划 10 个路段..."
for i in {0..9}; do
  from_idx=$i
  to_idx=$((i+1))
  
  from_info=${waypoints[$from_idx]}
  to_info=${waypoints[$to_idx]}
  
  from_lng=$(echo $from_info | cut -d',' -f1)
  from_lat=$(echo $from_info | cut -d',' -f2)
  from_name=$(echo $from_info | cut -d':' -f2)
  
  to_lng=$(echo $to_info | cut -d',' -f1)
  to_lat=$(echo $to_info | cut -d',' -f2)
  to_name=$(echo $to_info | cut -d':' -f2)
  
  echo "规划 [$from_idx→$to_idx] $from_name → $to_name"
  
  response=$(curl -s "https://restapi.amap.com/v4/direction/bicycling?key=${AMAP_KEY}&origin=${from_lng},${from_lat}&destination=${to_lng},${to_lat}")
  
  echo "$response" > /tmp/segment_${from_idx}_${to_idx}.json
  
  # Extract path count
  path_count=$(echo "$response" | python3 -c "import sys,json; d=json.load(sys.stdin); p=d.get('data',{}).get('paths',[]); print(len(p[0]['steps']) if p else 0)" 2>/dev/null || echo "0")
  
  echo "  → 获取 $path_count 步驟"
  
  sleep 0.5
done

echo "完成！"
