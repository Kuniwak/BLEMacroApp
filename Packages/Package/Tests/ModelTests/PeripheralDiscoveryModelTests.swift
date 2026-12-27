import Testing
import CoreBluetooth
import ConcurrentCombine
import CoreBluetoothStub
import Models
import ModelStubs
import MirrorDiffKit


private struct TestCase: CustomStringConvertible {
    let description: String
    let discoveryState: PeripheralDiscoveryModelState
    let centralManagerState: CBManagerState
    let action: ((StubSendableCentralManager, PeripheralDiscoveryModel) -> Void)?
    let expected: [PeripheralDiscoveryModelState]
    let sourceLocation: SourceLocation
}


private func testCases() -> [TestCase] {
    return [
        TestCase(
            description: "t0",
            discoveryState: .idle(requestedDiscovery: false),
            centralManagerState: .unknown,
            action: nil,
            expected: [.idle(requestedDiscovery: false)],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t1",
            discoveryState: .idle(requestedDiscovery: true),
            centralManagerState: .unknown,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOn },
            expected: [
                .idle(requestedDiscovery: true),
                .discovering(.empty),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t2",
            discoveryState: .idle(requestedDiscovery: false),
            centralManagerState: .unknown,
            action: { _, discovery in discovery.startScan() },
            expected: [
                .idle(requestedDiscovery: false),
                .idle(requestedDiscovery: true),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t3",
            discoveryState: .ready,
            centralManagerState: .poweredOn,
            action: { _, discovery in discovery.startScan() },
            expected: [
                .ready,
                .discovering(.empty),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t4",
            discoveryState: .idle(requestedDiscovery: true),
            centralManagerState: .poweredOn,
            action: { centralmanager, _ in centralmanager.didUpdateStateSubject.value = .poweredOn },
            expected: [
                .idle(requestedDiscovery: true),
                .discovering(.empty),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t5",
            discoveryState: .discovering(.empty),
            centralManagerState: .poweredOn,
            action: { centralmanager, _ in
                centralmanager.didDiscoverPeripheralSubject
                    .send((
                        peripheral: StubPeripheral(
                            identifier: StubUUID.from(byte: 1),
                            name: "Example",
                            state: .disconnected
                        ),
                        advertisementData: [:],
                        rssi: -50
                    ))
            },
            expected: [
                .discovering(.empty),
                .discovering(.init(ordered: [
                    .init(
                        peripheral: StubPeripheralModel(state: .init(
                            uuid: StubUUID.from(byte: 1),
                            name: .success("Example"),
                            rssi: .success(-50),
                            manufacturerData: nil,
                            advertisementData: [:],
                            connection: .disconnected,
                            discovery: .notDiscoveredYet
                        )),
                        connection: StubConnectionModel(state: .disconnected)
                    ),
                ])),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t6",
            discoveryState: .discovering(.empty),
            centralManagerState: .poweredOn,
            action: { _, discoveryModel in discoveryModel.stopScan() },
            expected: [
                .discovering(.empty),
                .discovered(.empty),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t7",
            discoveryState: .discovered(.empty),
            centralManagerState: .poweredOn,
            action: { _, discoveryModel in discoveryModel.startScan() },
            expected: [
                .discovered(.empty),
                .discovering(.empty),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t8",
            discoveryState: .idle(requestedDiscovery: false),
            centralManagerState: .unknown,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .unsupported },
            expected: [
                .idle(requestedDiscovery: false),
                .discoveryFailed(.unsupported),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t9",
            discoveryState: .idle(requestedDiscovery: true),
            centralManagerState: .unknown,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .unsupported },
            expected: [
                .idle(requestedDiscovery: true),
                .discoveryFailed(.unsupported),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t10",
            discoveryState: .idle(requestedDiscovery: false),
            centralManagerState: .unknown,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOff },
            expected: [
                .idle(requestedDiscovery: false),
                .discoveryFailed(.powerOff),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t11",
            discoveryState: .idle(requestedDiscovery: true),
            centralManagerState: .unknown,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOff },
            expected: [
                .idle(requestedDiscovery: true),
                .discoveryFailed(.powerOff),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t12",
            discoveryState: .ready,
            centralManagerState: .poweredOn,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOff },
            expected: [
                .ready,
                .discoveryFailed(.powerOff),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t13",
            discoveryState: .discovering(.empty),
            centralManagerState: .poweredOn,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOff },
            expected: [
                .discovering(.empty),
                .discoveryFailed(.powerOff),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t14",
            discoveryState: .discovered(.empty),
            centralManagerState: .poweredOn,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOff },
            expected: [
                .discovered(.empty),
                .discoveryFailed(.powerOff),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t15",
            discoveryState: .discoveryFailed(.unauthorized),
            centralManagerState: .poweredOff,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOff },
            expected: [
                .discoveryFailed(.unauthorized),
                .discoveryFailed(.powerOff),
            ],
            sourceLocation: #_sourceLocation
        ),
        TestCase(
            description: "t16",
            discoveryState: .discoveryFailed(.unauthorized),
            centralManagerState: .poweredOff,
            action: { centralManager, _ in centralManager.didUpdateStateSubject.value = .poweredOn },
            expected: [
                .discoveryFailed(.unauthorized),
                .ready
            ],
            sourceLocation: #_sourceLocation
        ),
    ]
}


@Test(arguments: testCases())
private func testPeripheralDiscoveryModel(testCase: TestCase) async throws {
    let centralManager = StubSendableCentralManager(state: testCase.centralManagerState)
    let discovery = PeripheralDiscoveryModel(observing: centralManager, startsWith: testCase.discoveryState)
    let recorder = Recorder(observing: discovery.stateDidChange.prefix(testCase.expected.count))
    
    if let action = testCase.action {
        action(centralManager, discovery)
    }
    
    let actual = try await recorder.values(timeout: 1)
    #expect(actual == testCase.expected, sourceLocation: testCase.sourceLocation)
}
