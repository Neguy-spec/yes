#!/usr/bin/env bash
set -euo pipefail
src=rahh.swift

lines=(4 20 1604 2058 2164 3164 4608 4863 5270 5869 6081 6983 7562 7754 8681 8805 \
       9218 9920 12763 12797 13114 13472 13501 13587 14359 14446 15443 16181 \
       16649 17007 17413 17941 18211 18234 23591 24605)

names=(TestApp ChessEngines BrainTraining CFOPReference ChessAnalysis ChessLab \
       ChessPgn CubeMoves Cube3D CubeState CubeCurriculumExt FingerDrills \
       Fingertricks HandLab HomeView LearnView LessonDetail CubeCurriculum \
       Drillz Practice LessonProgress ShakeUnlock Spotify TrainerTheme \
       ZBAcademyViews ZBLLData ZBAcademyData ZBWalkthrough ZBLSCases ChessSaves \
       ChessEngineLibrary RahhStyle ChessPlayLab WorkshopViews WorkshopData)

total=$(wc -l < "$src")
declare -A lname
mapfile -t sorted < <(printf '%s\n' "${lines[@]}" | sort -n)
for i in "${!lines[@]}"; do lname[${lines[$i]}]=${names[$i]}; done

mkdir -p split
for i in "${!sorted[@]}"; do
  start=${sorted[$i]}
  if (( i + 1 < ${#sorted[@]} )); then end=$(( ${sorted[$((i+1))]} - 1 )); else end=$total; fi
  sed -n "${start},${end}p" "$src" > "split/${lname[$start]}.swift"
done

git rm -q --cached rahh.swift rahh_part_0 rahh_part_1 rahh_part_2 rahh_part_3 rahh_part_4 rahh_part_5
rm -f rahh.swift rahh_part_0 rahh_part_1 rahh_part_2 rahh_part_3 rahh_part_4 rahh_part_5
rm -f split_rahh.sh
echo "Done:" && ls -lh split
