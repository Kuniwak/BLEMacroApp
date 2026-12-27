SCHEME := BLEMacroApp
SCRIPTS_PATH := Scripts
XCODEBUILD_SCRIPTS_PATH := ${SCRIPTS_PATH}/xcodebuild-scripts

.PHONY: all
all: clean test

Logs:
	mkdir Logs

.PHONY: test
test: test-iOS

.PHONY: test-iOS
test-iOS: Logs
	# ====== Test on iOS ======
	"${XCODEBUILD_SCRIPTS_PATH}/test" "${SCHEME}" "iOS-" "iPhone " "Logs/xcodebuild-test-iOS.log" "build/junit-iOS.xml"

.PHONY: clean
clean:
	git clean -fdx
