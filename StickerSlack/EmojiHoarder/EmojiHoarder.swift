//
//  EmojiHoarder.swift
//  StickerSlack
//
//  Created by neon443 on 15/10/2025.
//

import Foundation
import SwiftUI
import Combine
import UniformTypeIdentifiers
#if canImport(Haptics)
import Haptics
#endif

class EmojiHoarder: BaseHoarder {
	static let container: URL = library.appendingPathComponent("Emojis", conformingTo: .directory)
	nonisolated static let localEmojiDB: URL = EmojiHoarder.library.appendingPathComponent("localEmojiDB.json", conformingTo: .fileURL)
	nonisolated static let localTrieDict: URL = EmojiHoarder.library.appendingPathComponent("localTrieDict.json", conformingTo: .fileURL)
	nonisolated static let packStore: URL = EmojiHoarder.library.appendingPathComponent("packStore.json", conformingTo: .fileURL)
	let endpoint: URL = URL(string: "https://cachet.dunkirk.sh/emojis")!
	
	@Published var emojis: [Emoji] = []
	@Published var emojiPacks: [EmojiPack] = []
	
	var trie: Trie = Trie()
	@Published var downloadedStickersArr: [String] = []
	
	@Published var letterStats: [EmojiHoarder.LetterStat] = []
	@Published var letterStatsSorting: EmojiHoarder.LetterStatSorting = .init(by: .letter, ascending: true)
	
	@Published var showWelcome: Bool = false
	
	@Published var usedStorage: Double = 1
	
	init(localOnly: Bool = false, skipIndex: Bool = false) {
		super.init()
		self.showWelcome = !UserDefaults.standard.bool(forKey: "showWelcome")
		self.usedStorage = UserDefaults.standard.double(forKey: "usedStorage")
		
		if !FileManager.default.fileExists(atPath: EmojiHoarder.container.safePath) {
			try! FileManager.default.createDirectory(at: EmojiHoarder.container, withIntermediateDirectories: true)
		}
		
		loadEmojiPacks()
		
		self.emojis = loadLocalDB()
		sendChangeNotif(for: .emojis)
		self.trie.dict = loadTrieDict()
		
		startLoading(localOnly: localOnly, skipIndex: skipIndex)
	}
	
	func startLoading(localOnly: Bool, skipIndex: Bool) {
		Task.detached {
			print(localOnly)
			if !skipIndex { await self.buildTrie() }
			
			if !localOnly {
				print("start loading remote db")
				await self.loadRemoteDB()
				print("end")
			}
			
			if !skipIndex {
				await self.buildTrie()
				await self.saveTrieDict()
			}
		}
	}
	
	func deleteAllStickers() async {
		await withTaskGroup { group in
			for i in emojis.indices {
				group.addTask {
					guard self.downloadedStickers.contains(self.emojis[i].name) else { return }
					await self.delete(emoji: self.emojis[i], skipStoreIndex: true)
				}
			}
		}
		await MainActor.run {
			downloadedStickers = []
			downloadedStickersArr = []
			sendChangeNotif(for: .downloadedEmojis)
			usedStorage = 0
		}
	}
	
	private func storeDB(data: Data) {
		try! data.write(to: EmojiHoarder.localEmojiDB)
	}
	
	func resetAllIndexes() {
		trie.root = TrieNode()
		trie.dict = [:]
		trie.wordlist = []
		try? FileManager.default.removeItem(at: EmojiHoarder.localEmojiDB)
		try? FileManager.default.removeItem(at: EmojiHoarder.localTrieDict)
		
		downloadedStickers = []
		sendChangeNotif(for: .downloadedEmojis)
		letterStats = []
		usedStorage = 0
		UserDefaults.standard.set(0.0, forKey: "usedStorage")
	}
	
	nonisolated private func saveTrieDict() async {
		guard let dataDict = try? encoder.encode(trie.dict) else {
			fatalError("failed to encode trie dict")
		}
		try! dataDict.write(to: EmojiHoarder.localTrieDict)
	}
	
	private func loadTrieDict() -> [String: Emoji] {
		guard FileManager.default.fileExists(atPath: EmojiHoarder.localTrieDict.safePath) else { return [:] }
		guard let dataDict = try? Data(contentsOf: EmojiHoarder.localTrieDict) else { return [:] }
		guard let decodedDict = try? decoder.decode([String:Emoji].self, from: dataDict) else {
			fatalError("failed to decode dict")
		}
		return decodedDict
	}
	
	nonisolated func buildTrie() async {
		let start = Date().timeIntervalSince1970
		var wordlist = trie.wordlist
		var dict = trie.dict
		for emoji in emojis {
			wordlist.insert(emoji.name)
			dict[emoji.name] = emoji
		}
		trie.wordlist = wordlist
		trie.dict = dict
		
		Task { @MainActor in
			self.usedStorage = UserDefaults.standard.double(forKey: "usedStorage")
		}
		if usedStorage == 0 {
			await calculateStorageUsage()
		}
		UserDefaults.standard.set(usedStorage, forKey: "usedStorage")
		
		await buildDownloadedStickers()
		print("done building trie in", Date().timeIntervalSince1970-start)
	}
	
	nonisolated override func buildDownloadedStickers(for stickerType: String = "Emojis") async {
		await super.buildDownloadedStickers(for: stickerType)
		await MainActor.run {
			downloadedStickersArr = Array(downloadedStickers).sorted()
		}
		sendChangeNotif(for: .downloadedEmojis)
	}
	
	nonisolated func calculateStorageUsage() async {
		var storageUsage: Double = 0
		
		let url = BaseHoarder.library.appendingPathComponent("Emojis", conformingTo: .directory)
		
		if let files = try? FileManager.default.contentsOfDirectory(atPath: url.safePath) {
			for file in files {
				
				guard let attr = try? FileManager.default.attributesOfItem(atPath: url.appendingPathComponent(file, conformingTo: .image).safePath) else { continue }
				storageUsage += Double(attr[FileAttributeKey.size] as! UInt64)
			}
		}
		print(storageUsage, "skgbp")
		UserDefaults.standard.set(storageUsage, forKey: "usedStorage")
		await Task { @MainActor in
			self.usedStorage = storageUsage
		}
	}
	
	private func loadLocalDB() -> [Emoji] {
		do {
			let localEmojiDB = try Data(contentsOf: EmojiHoarder.localEmojiDB)
			let decoded = try decoder.decode([Emoji].self, from: localEmojiDB)
			return decoded
		} catch {
			print(error)
			print(error.localizedDescription)
			return []
		}
	}
	
	nonisolated private func loadRemoteDB() async {
		async let fetched = self.fetchRemoteDB()
		if let fetched = await fetched,
		   await fetched != self.emojis {
			await MainActor.run {
				withAnimation(.snappy) { self.emojis = fetched }
				sendChangeNotif(for: .emojis)
			}
		}
	}
	
	nonisolated private func fetchRemoteDB() async -> [Emoji]? {
		do {
			async let (data, _) = try URLSession.shared.data(from: endpoint)
			let decoded: [SlackResponse] = try decoder.decode([SlackResponse].self, from: await data)
			try storeDB(data: await data)
			return SlackResponse.toEmojis(from: decoded)
		} catch {
			print(error.localizedDescription)
			return nil
		}
	}
	
	//MARK: emojis
	func downloadAllStickers() async {
		let start: Date = .now
		
		let cores = ProcessInfo.processInfo.processorCount-1
		var ranges: [Range<Int>] = []
		for i in 0..<cores {
			let onething = emojis.count/cores
			ranges.append(onething*i..<onething + (onething*i))
			if i == (0..<cores).last {
				let last = ranges.last!
				ranges.removeLast()
				ranges.append(onething*i..<(onething + (onething*i)+emojis.count-last.upperBound))
			}
		}
		
		await withTaskGroup { group in
			for range in ranges {
				group.addTask {
					for i in range {
						await self.download(emoji: self.emojis[i], skipStoreIndex: true)
					}
				}
			}
		}
		
		print(Date.now.timeIntervalSince(start))
	}
	
	nonisolated func batchDownload(emojis emojisToDownload: [any StickerProtocol]) async {
		await withTaskGroup { group in
			for emoji in emojisToDownload {
				group.addTask {
					await self.download(emoji: emoji, skipStoreIndex: true)
				}
			}
		}
		await buildDownloadedStickers()
		await calculateStorageUsage()
	}
	
	override nonisolated func download(emoji: (any StickerProtocol)?, skipStoreIndex: Bool = false) async {
		guard let emoji else { return }
		guard !downloadedStickers.contains(emoji.name) else { return }
		await super.download(emoji: emoji, skipStoreIndex: skipStoreIndex)
		
		await MainActor.run {
			if !skipStoreIndex {
				if let size = try? FileManager.default.attributesOfItem(atPath: emoji.localImageURL.safePath)[FileAttributeKey.size] as! UInt64 {
					self.usedStorage += Double(size)
					UserDefaults.standard.set(self.usedStorage, forKey: "usedStorage")
				}
				
				let _ = withAnimation(.snappy) {
					self.downloadedStickers.insert(emoji.name)
					self.downloadedStickersArr.append(emoji.name)
					sendChangeNotif(for: .downloadedEmojis)
				}
			}
		}
	}
	
	nonisolated func batchDelete(emojis emojisToDelete: [any StickerProtocol]) async {
		await withTaskGroup { group in
			for emoji in emojisToDelete {
				group.addTask {
					await self.delete(emoji: emoji, skipStoreIndex: true)
				}
			}
		}
		await buildDownloadedStickers()
		await calculateStorageUsage()
	}
	
	nonisolated override func delete(emoji: (any StickerProtocol)?, skipStoreIndex: Bool = false) async {
		guard let emoji else { return }
		
		await MainActor.run {
			if let size = try? FileManager.default.attributesOfItem(atPath: emoji.localImageURL.safePath)[FileAttributeKey.size] as? UInt64 {
				self.usedStorage -= Double(size)
				UserDefaults.standard.set(self.usedStorage, forKey: "usedStorage")
			}
		}
		
		await super.delete(emoji: emoji, skipStoreIndex: skipStoreIndex)
		
		if !skipStoreIndex {
			await MainActor.run {
				let _ = withAnimation(.snappy) {
					downloadedStickers.remove(emoji.name)
					downloadedStickersArr.removeAll(where: { $0 == emoji.name })
					sendChangeNotif(for: .downloadedEmojis)
				}
			}
		}
	}
	
	func setShowWelcome(to newValue: Bool) {
		UserDefaults.standard.set(!newValue, forKey: "showWelcome")
		self.showWelcome = newValue
	}
	
	//MARK: notifications
	func sendChangeNotif(for notifFor: NotifCategory) {
		let nc = NotificationCenter.default
		nc.post(name: notifFor.name, object: nil)
	}
	
	enum NotifCategory {
		case emojis
		case downloadedEmojis
		case packs
		
		var name: Notification.Name {
			switch self {
			case .emojis:
				Notification.Name("EmojiHoarder.notif.emojis")
			case .downloadedEmojis:
				Notification.Name("EmojiHoarder.notif.downloadedEmojis")
			case .packs:
				Notification.Name("EmojiHoarder.notif.packs")
			}
		}
	}
}
