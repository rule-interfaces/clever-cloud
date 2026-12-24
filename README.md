# clever-cloud

Clever Cloud's API, for Swift

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/clever-cloud", branch: "main")`
- `.product(name: "Clever Cloud", package: "clever-cloud")`
- `.product(name: "Clever Cloud Release", package: "clever-cloud")`, which needs `traits: ["Release"]` on the `.package` line

## Products

- `Clever Cloud` (library)
- `Clever Cloud Release` (library)

## Traits

- `Release`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Clever_Cloud

- `Clever` (enum)
- `Clever.Cloud` (enum)
- `Clever.Cloud.API` (struct)
- `Clever.Cloud.API.Interface` (protocol)
- `Clever.Cloud.Application` (struct)
- `Clever.Cloud.Application.Alias` (typealias)
- `Clever.Cloud.Application.ID` (typealias)
- `Clever.Cloud.Deployment` (struct)
- `Clever.Cloud.Deployment.ID` (typealias)
- `Clever.Cloud.Deployment.State` (enum)
- `Clever.Cloud.Failure` (struct)

## Operations

### `Clever.Cloud.API`

- `link(_:in:)`
- `deploy(from:)`
- `activity(of:)`
