# Applies and verifies the registered Microsoft Store package identity for SnapFlows.
$ErrorActionPreference = 'Stop'

$identityName = 'PPVL.SnapFlows'
$publisher = 'CN=EBB6EC99-7BEB-45B7-BC71-9C6EB8521731'
$publisherDisplayName = 'PPV_L'
$displayName = 'SnapFlows'
$storeId = '9PC9BBB2R0JB'
$manifestPath = Join-Path $PSScriptRoot 'Package.appxmanifest'

if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    throw "Package manifest not found: $manifestPath"
}
if ($identityName -notmatch '^[A-Za-z0-9.-]{3,50}$') {
    throw 'The registered package identity name has an invalid format.'
}
if ($publisher -notmatch '^CN=[A-Fa-f0-9-]{36}$') {
    throw 'The registered publisher subject has an invalid format.'
}
if ($storeId -notmatch '^[A-Z0-9]{12}$') {
    throw 'The Microsoft Store product ID has an invalid format.'
}

[xml]$manifest = Get-Content -Raw -LiteralPath $manifestPath
$identityNode = $manifest.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Identity']")
$propertiesNode = $manifest.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Properties']")
$applicationNode = $manifest.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Applications']/*[local-name()='Application']")
$visualElementsNode = $manifest.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Applications']/*[local-name()='Application']/*[local-name()='VisualElements']")
if ($null -eq $identityNode -or $null -eq $propertiesNode -or $null -eq $applicationNode -or $null -eq $visualElementsNode) {
    throw 'The package manifest is missing an expected identity, properties, or application element.'
}

$displayNameNode = $propertiesNode.SelectSingleNode("*[local-name()='DisplayName']")
$publisherDisplayNameNode = $propertiesNode.SelectSingleNode("*[local-name()='PublisherDisplayName']")
if ($null -eq $displayNameNode -or $null -eq $publisherDisplayNameNode) {
    throw 'The package manifest is missing DisplayName or PublisherDisplayName.'
}

$identityNode.SetAttribute('Name', $identityName)
$identityNode.SetAttribute('Publisher', $publisher)
$displayNameNode.InnerText = $displayName
$publisherDisplayNameNode.InnerText = $publisherDisplayName
$visualElementsNode.SetAttribute('DisplayName', $displayName)
$manifest.Save($manifestPath)

[xml]$verified = Get-Content -Raw -LiteralPath $manifestPath
$verifiedIdentity = $verified.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Identity']")
$verifiedProperties = $verified.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Properties']")
$verifiedPackagePublisher = $verifiedProperties.SelectSingleNode("*[local-name()='PublisherDisplayName']")
$verifiedDisplayName = $verifiedProperties.SelectSingleNode("*[local-name()='DisplayName']")
if ($verifiedIdentity.GetAttribute('Name') -cne $identityName -or
    $verifiedIdentity.GetAttribute('Publisher') -cne $publisher -or
    $verifiedPackagePublisher.InnerText -cne $publisherDisplayName -or
    $verifiedDisplayName.InnerText -cne $displayName) {
    throw 'The package manifest identity did not match the registered Microsoft Store identity after writing.'
}

Write-Host "Verified package identity: $identityName"
Write-Host "Verified publisher: $publisher"
Write-Host "Publisher display name: $publisherDisplayName"
Write-Host "Microsoft Store ID: $storeId"
Write-Host "Store page: https://apps.microsoft.com/detail/$storeId"
