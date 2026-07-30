# Keyboard Quest

iPhone용 SwiftUI 미니 앱입니다. 이미지에서 영감을 받은 3D 키캡을 탭하면 햅틱 피드백과 눌림 애니메이션이 발생하고, 상단의 로봇 캐릭터가 해당 키 위치로 이동합니다.

## 실행

macOS에서 [KeyboardQuest.xcodeproj](KeyboardQuest.xcodeproj)를 Xcode 15 이상으로 열고, iPhone 시뮬레이터 또는 실제 기기를 선택해 실행하세요. 배포 대상은 iOS 17.0입니다.

실제 기기에서만 햅틱을 느낄 수 있습니다. 시뮬레이터는 화면 애니메이션만 확인할 수 있습니다.

## 구성

- `KeyboardQuest/ContentView.swift`: 키보드 UI, 키 눌림/캐릭터 이동, 햅틱
- `KeyboardQuest/KeyboardQuestApp.swift`: 앱 진입점
