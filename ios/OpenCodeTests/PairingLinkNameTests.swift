import Foundation
import Testing
@testable import OpenCode

/// A pairing QR payload or deep link's optional `name` names the server it pairs.
struct PairingLinkNameTests {
  @Test
  func theQRPayloadAndDeepLinkCarryAName() throws {
    let qr = try #require(OpenCodePairingLink.decode(#"{"code":"abc","urls":["https://box.example"],"name":" Anomaly Box "}"#))
    #expect(qr.name == "Anomaly Box")
    let deepLink = try #require(OpenCodePairingLink.decode("opencode-ios://pair?code=abc&url=https://box.example&name=Anomaly%20Box"))
    #expect(deepLink == qr)
    #expect(qr.normalizedForRedemption.server.name == "Anomaly Box")
    // Sharing keeps it.
    #expect(OpenCodePairingLink.decode(try #require(qr.deepLinkURL).absoluteString) == qr)
  }

  @Test(arguments: [
    #"{"code":"abc","urls":["https://box.example"]}"#,
    #"{"code":"abc","urls":["https://box.example"],"name":"  "}"#,
    "opencode-ios://pair?code=abc&url=https://box.example",
    "opencode-ios://pair?code=abc&url=https://box.example&name=",
  ])
  func withoutANameNothingChanges(text: String) throws {
    let link = try #require(OpenCodePairingLink.decode(text))
    #expect(link == OpenCodePairingLink(origin: "https://box.example", code: "abc"))
    #expect(link.deepLinkURL?.absoluteString == "opencode-ios://pair?code=abc&url=https://box.example")
  }

  @Test(arguments: [
    "opencode-ios://pair?code=abc&url=https://box.example&name=A&name=B",
    "opencode-ios://pair?code=abc&url=https://box.example&name=A&label=B",
  ])
  func otherAndRepeatedParametersAreStillRejected(text: String) {
    #expect(OpenCodePairingLink.decode(text) == nil)
  }

  @Test
  func theLinksNameWinsOverTheComputersButNotTheUsers() async throws {
    let fixture = WireFixture { request in
      guard request.route == "GET /auth/connect/abc" else { return .status(404) }
      return .json(status: 200, body: #"{"token":"1790000000.synthetic_token_signature","device":{"name":"exe-vm"}}"#)
    }
    defer { fixture.close() }

    let link = try #require(OpenCodePairingLink.decode("opencode-ios://pair?code=abc&url=\(fixture.server.url)&name=Anomaly%20Box"))
    let paired = try await OpenCodeClient.liveValue.redeemPairing(link)
    #expect(paired.name == "Anomaly Box")
    #expect(paired.keepingLocalSettings(of: []).name == "Anomaly Box")
    let renamed = OpenCodeServer(url: paired.url, username: "opencode", password: "1780000000.old", name: "Desk")
    #expect(paired.keepingLocalSettings(of: [renamed]).name == "Desk")
  }

  @Test
  func codexRemoteLinksDecodeDirectAndRelayBridges() throws {
    let token = "Ab3_x-9QAb3_x-9Q"
    let direct = try #require(
      OpenCodePairingLink.decode(
        "codexremote://pair?v=1&direct=http%3A%2F%2F192.168.1.10%3A8787&token=\(token)&name=Office%20PC"
      )
    )
    #expect(direct == OpenCodePairingLink(origin: "http://192.168.1.10:8787", code: token, name: "Office PC"))

    let relay = try #require(
      OpenCodePairingLink.decode("codexremote://pair?v=1&relay=https%3A%2F%2Frelay.example&token=\(token)")
    )
    #expect(relay == OpenCodePairingLink(origin: "https://relay.example/c/\(token)", code: token))
    #expect(OpenCodePairingLink.decode(try #require(relay.deepLinkURL).absoluteString) == relay)
    #expect(OpenCodePairingLink.shouldHandleOpenURL(URL(string: "codexremote://pair?direct=http://box:8787&token=\(token)")!))
    #expect(OpenCodePairingLink.decode("codexremote://pair?direct=http://box:8787") == nil)
    #expect(OpenCodePairingLink.decode("codexremote://pair?token=\(token)") == nil)
  }
}
