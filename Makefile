APP_NAME = YOUR_APP_NAME
SIMULATOR = iPhone 17
XCRESULT_JA = docs/screenshots/output_ja.xcresult
XCRESULT_EN = docs/screenshots/output_en.xcresult
RAW_DIR = docs/screenshots/raw
PROCESSED_DIR = docs/screenshots/processed
FASTLANE_SS_DIR = fastlane/screenshots
DEVICE_PREFIX = iPhone 17 Pro Max

.PHONY: screenshots screenshots-capture screenshots-extract screenshots-process screenshots-deploy screenshots-upload clean-screenshots
.PHONY: test test-e2e lint typecheck

# ========================================
# テスト
# ========================================

## ユニット・インテグレーションテスト
test:
	npm test

## E2E テスト（Detox, iOS Simulator）
test-e2e:
	npx detox build --configuration ios.sim.release
	npx detox test --configuration ios.sim.release

## Lint
lint:
	npm run lint

## 型チェック
typecheck:
	npx tsc --noEmit

# ========================================
# App Store スクリーンショット
# ========================================

## 一括生成（撮影→加工→配置）
screenshots: screenshots-capture screenshots-extract screenshots-process screenshots-deploy

## Step 1: Detox E2E でスクリーンショット撮影（JA + EN）
screenshots-capture:
	@echo "Capturing screenshots (ja)..."
	@rm -rf $(XCRESULT_JA)
	npx detox test --configuration ios.sim.release \
		--testNamePattern "ScreenshotTests" \
		-- --language ja --region JP \
		2>&1 | tee docs/screenshots/capture_ja.log || true
	@echo "Capturing screenshots (en)..."
	npx detox test --configuration ios.sim.release \
		--testNamePattern "ScreenshotTests" \
		-- --language en --region US \
		2>&1 | tee docs/screenshots/capture_en.log || true

## Step 2: スクリーンショット抽出
screenshots-extract:
	@echo "Extracting screenshots..."
	@mkdir -p $(RAW_DIR)/ja $(RAW_DIR)/en

## Step 3: デバイスフレーム + テキスト合成
screenshots-process:
	@echo "Processing screenshots..."
	@rm -rf $(PROCESSED_DIR)/*
	pip3 install -q Pillow PyYAML
	python3 docs/screenshots/scripts/process_screenshots.py --locale all

## Step 4: fastlane/screenshots/ に配置
screenshots-deploy:
	@echo "Deploying to fastlane/screenshots/..."
	@rm -rf $(FASTLANE_SS_DIR)/ja $(FASTLANE_SS_DIR)/en-US
	@mkdir -p $(FASTLANE_SS_DIR)/ja $(FASTLANE_SS_DIR)/en-US
	@for f in $(PROCESSED_DIR)/ja/*.png; do \
		base=$$(basename "$$f"); \
		cp "$$f" "$(FASTLANE_SS_DIR)/ja/$(DEVICE_PREFIX)-$$base"; \
	done
	@for f in $(PROCESSED_DIR)/en/*.png; do \
		base=$$(basename "$$f"); \
		cp "$$f" "$(FASTLANE_SS_DIR)/en-US/$(DEVICE_PREFIX)-$$base"; \
	done

## Step 5: App Store Connect にアップロード
screenshots-upload:
	bundle exec fastlane ios upload_screenshots

clean-screenshots:
	rm -rf $(RAW_DIR)/ja/* $(RAW_DIR)/en/* $(PROCESSED_DIR)/*
