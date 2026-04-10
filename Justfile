default:
    @just --list

# regenerate xcodeproj from project.yml
generate:
    cd ios && xcodegen generate

# build for simulator
build:
    cd ios && xcodebuild -project dictpaste.xcodeproj -scheme dictpaste -sdk iphonesimulator build

# clean build artifacts
clean:
    cd ios && xcodebuild -project dictpaste.xcodeproj -scheme dictpaste clean
