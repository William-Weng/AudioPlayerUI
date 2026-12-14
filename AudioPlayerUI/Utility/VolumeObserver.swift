//
//  VolumeObserver.swift
//  AudioPlayerUI
//
//  Created by William.Weng on 2026/12/14.
//

import SwiftUI
import AVFoundation
import Observation

/// 觀察系統音量
@MainActor @Observable
final class VolumeObserver {
    
    /// 系統目前音量 (0.0 ~ 1.0)
    var systemVolume: Float = AVAudioSession.sharedInstance().outputVolume
    
    @ObservationIgnored
    private var volumeObservation: NSKeyValueObservation?
    
    @ObservationIgnored
    private let session = AVAudioSession.sharedInstance()
    
    init() {
        setupAudioSession()
        startObserving()
    }
    
    deinit {
        volumeObservation?.invalidate()
    }
}

// MARK: - 公用工具
extension VolumeObserver {
    
    /// 根據 App 當前的場景狀態（ScenePhase）同步更新系統音量
    /// - Parameter phase: App 目前的場景狀態（例如：.active, .inactive, .background）
    func updateSystemVolume(at phase: ScenePhase) {
        
        guard phase == .active else { return }
        
        setupAudioSession()
        systemVolume = AVAudioSession.sharedInstance().outputVolume
    }
}

// MARK: - 小工具
private extension VolumeObserver {
    
    /// 透過 KVO 即時監聽實體音量鍵變化
    func startObserving() {
        
        volumeObservation = session.observe(\.outputVolume, options: [.new]) { [weak self] _, change in
            guard let self, let newVolume = change.newValue else { return }
            Task { @MainActor in self.systemVolume = newVolume }
        }
    }
    
    /// 啟用 AudioSession（確保能即時收到硬體音量鍵通知）
    func setupAudioSession() {
        
        do {
            try session.setActive(true)
        } catch {
            print("AVAudioSession 啟用失敗: \(error)")
        }
    }
}
