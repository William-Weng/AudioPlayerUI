//
//  Constant.swift
//  AudioPlayerUI
//
//  Created by William.Wng on 2026/7/24.
//

import SwiftUI

/// 播放器的播放狀態
enum PlayerState: String, CaseIterable {
    
    case none               // 尚未載入或初始狀態
    case playing            // 播放中
    case paused             // 已暫停
    case finished           // 已播放完畢
}

/// 播放功能鍵的狀態,依序循環切換:
/// 無 → 單曲循環 → 連續播放 → 單曲循環 + 連續播放 → 無
/// 使用 `Int` rawValue,讓 `next()` 可用索引計算下一個狀態
enum FunctionState: Int, CaseIterable {
    
    case none                   // 關閉循環與連續播放
    case loop                   // 單曲循環播放
    case autoNextTrack          // 播完後自動播放下一首
    case loopAndAutoNextTrack   // 同時開啟循環與連續播放
}

// MARK: - 外觀設定
extension FunctionState {
    
    /// 目前狀態對應的按鈕外觀(圖示、標題、顏色)
    var setting: ButtonSetting { parseSetting() }
}

// MARK: - 原地切換
extension FunctionState {

    /// 將自己改成下一個狀態(原地修改)
    /// 需在 `var` 上呼叫;最後一個狀態會回到 `.none`
    mutating func toggleNext() { self = next() }
}

// MARK: - 狀態運算與外觀對應
extension FunctionState {

    /// 取得下一個狀態,不修改自己
    /// - Returns: 下一個狀態;到達最後一個時以取餘數方式回到第一個
    func next() -> Self {
        let nextIndex = (rawValue + 1) % Self.allCases.count
        return Self.allCases[nextIndex]
    }
    
    /// 依目前狀態產生對應的按鈕外觀
    /// - Returns: 包含 SF Symbol 圖示名稱、顯示標題與顏色的 `ButtonSetting`
    ///   - 關閉:灰色;開啟:紅色
    func parseSetting() -> ButtonSetting {
        switch self {
        case .none: .init(iconName: "repeat", title: "循環與連續播放已關閉", color: Color(.systemGray3))
        case .loop: .init(iconName: "repeat.1", title: "單曲循環播放已開啟", color: Color(.systemRed))
        case .autoNextTrack: .init(iconName: "forward", title: "連續播放已開啟", color: Color(.systemRed))
        case .loopAndAutoNextTrack: .init(iconName: "repeat", title: "循環與連續播放已開啟", color: Color(.systemRed))
        }
    }
}
