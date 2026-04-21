targetScope = 'resourceGroup'

@description('Suffix 5 karakter untuk Storage Account. Hanya huruf kecil/angka.')
@minLength(5)
@maxLength(5)
param storageNameSuffix string

@description('Lokasi utama resource.')
param location string = 'southeastasia'

@description('Lokasi Azure Static Web Apps.')
param staticWebAppLocation string = 'eastasia'

@description('Lokasi Azure Anomaly Detector.')
@allowed([
  'southeastasia'
  'eastasia'
])
param anomalyDetectorLocation string = 'southeastasia'

@description('URL source GitHub untuk Static Web App. Kosongkan jika ingin connect repo belakangan.')
param staticWebAppSourceUrl string = ''

@description('Branch source code untuk Static Web App.')
param staticWebAppBranch string = 'main'

@description('URL Panel Harga Kemendag untuk HTTP linked service ADF.')
param kemendagUrl string = 'https://ews.kemendag.go.id'

@description('Start date trigger ADF dalam UTC. 01:00 UTC = 08:00 WIB.')
param triggerStartDateUtc string = '${substring(utcNow(), 0, 10)}T01:00:00Z'

@description('Subscription ID untuk secret AML-SUBSCRIPTION-ID.')
param amlSubscriptionId string = subscription().subscriptionId

var tags = {
  project: 'panganwatch'
  env: 'dev'
  competition: 'datathon2026'
}

var storageApiVersion = '2023-05-01'
var storageAccountName = toLower('stpanganwatch${storageNameSuffix}')
var dataFactoryName = 'adf-panganwatch'
var amlWorkspaceName = 'aml-panganwatch'
var amlClusterName = 'cpu-cluster-sm'
var amlComputeInstanceName = 'ci-dev-notebook'
var anomalyDetectorName = 'anomdet-panganwatch'
var functionAppName = 'func-panganwatch-api'
var functionPlanName = 'plan-panganwatch-consumption'
var appInsightsName = 'appi-panganwatch'
var keyVaultName = 'kv-panganwatch'
var staticWebAppName = 'stapp-panganwatch'
var expectedStaticWebAppOrigin = 'https://${staticWebAppName}.azurestaticapps.net'

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  kind: 'StorageV2'
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
  }
}

resource storageBlobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storageAccount
  name: 'default'
}

resource rawDataContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: storageBlobService
  name: 'raw-data'
  properties: {
    publicAccess: 'None'
  }
}

resource processedDataContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: storageBlobService
  name: 'processed-data'
  properties: {
    publicAccess: 'None'
  }
}

resource modelArtifactsContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: storageBlobService
  name: 'model-artifacts'
  properties: {
    publicAccess: 'None'
  }
}

resource predictionsContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: storageBlobService
  name: 'predictions'
  properties: {
    publicAccess: 'None'
  }
}

resource webExportsContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: storageBlobService
  name: 'web-exports'
  properties: {
    publicAccess: 'Blob'
  }
}

resource storageLifecyclePolicy 'Microsoft.Storage/storageAccounts/managementPolicies@2023-05-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    policy: {
      rules: [
        {
          name: 'delete-raw-data-after-180-days'
          enabled: true
          type: 'Lifecycle'
          definition: {
            actions: {
              baseBlob: {
                delete: {
                  daysAfterModificationGreaterThan: 180
                }
              }
            }
            filters: {
              blobTypes: [
                'blockBlob'
              ]
              prefixMatch: [
                'raw-data/'
              ]
            }
          }
        }
        {
          name: 'delete-predictions-after-30-days'
          enabled: true
          type: 'Lifecycle'
          definition: {
            actions: {
              baseBlob: {
                delete: {
                  daysAfterModificationGreaterThan: 30
                }
              }
            }
            filters: {
              blobTypes: [
                'blockBlob'
              ]
              prefixMatch: [
                'predictions/'
              ]
            }
          }
        }
      ]
    }
  }
}

var storageConnectionString = 'DefaultEndpointsProtocol=https;AccountName=${storageAccount.name};AccountKey=${listKeys(storageAccount.id, storageApiVersion).keys[0].value};EndpointSuffix=${environment().suffixes.storage}'

resource dataFactory 'Microsoft.DataFactory/factories@2018-06-01' = {
  name: dataFactoryName
  location: location
  tags: tags
}

resource adfBlobLinkedService 'Microsoft.DataFactory/factories/linkedservices@2018-06-01' = {
  parent: dataFactory
  name: 'LS_BlobStorage'
  properties: {
    type: 'AzureBlobStorage'
    typeProperties: {
      connectionString: {
        type: 'SecureString'
        value: storageConnectionString
      }
    }
    annotations: [
      'Koneksi Blob Storage untuk ingest pipeline PanganWatch'
    ]
  }
}

resource adfHttpLinkedService 'Microsoft.DataFactory/factories/linkedservices@2018-06-01' = {
  parent: dataFactory
  name: 'LS_HttpKemendag'
  properties: {
    type: 'HttpServer'
    typeProperties: {
      url: kemendagUrl
      authenticationType: 'Anonymous'
      enableServerCertificateValidation: true
    }
    annotations: [
      'Koneksi HTTP ke Panel Harga Kemendag'
    ]
  }
}

resource adfPipeline 'Microsoft.DataFactory/factories/pipelines@2018-06-01' = {
  parent: dataFactory
  name: 'PL_IngestHargaHarian'
  properties: {
    activities: []
    annotations: [
      'Stub pipeline ingest harian harga komoditas pangan'
    ]
  }
}

resource adfTrigger 'Microsoft.DataFactory/factories/triggers@2018-06-01' = {
  parent: dataFactory
  name: 'TR_Daily0800'
  properties: {
    type: 'ScheduleTrigger'
    typeProperties: {
      recurrence: {
        frequency: 'Day'
        interval: 1
        startTime: triggerStartDateUtc
        timeZone: 'UTC'
        schedule: {
          hours: [
            1
          ]
          minutes: [
            0
          ]
        }
      }
    }
    pipelines: [
      {
        pipelineReference: {
          referenceName: 'PL_IngestHargaHarian'
          type: 'PipelineReference'
        }
        parameters: {}
      }
    ]
    annotations: [
      'Daily trigger 08:00 WIB (01:00 UTC)'
    ]
  }
}

resource amlWorkspace 'Microsoft.MachineLearningServices/workspaces@2023-04-01' = {
  name: amlWorkspaceName
  location: location
  tags: tags
  identity: {
    type: 'SystemAssigned'
  }
  sku: {
    name: 'Basic'
    tier: 'Basic'
  }
  properties: {
    friendlyName: amlWorkspaceName
    storageAccount: storageAccount.id
    publicNetworkAccess: 'Enabled'
  }
}

resource amlCluster 'Microsoft.MachineLearningServices/workspaces/computes@2023-04-01' = {
  parent: amlWorkspace
  name: amlClusterName
  location: location
  properties: {
    computeType: 'AmlCompute'
    properties: {
      vmSize: 'Standard_DS2_v2'
      enableNodePublicIp: false
      scaleSettings: {
        minNodeCount: 0
        maxNodeCount: 2
        nodeIdleTimeBeforeScaleDown: 'PT5M'
      }
      remoteLoginPortPublicAccess: 'Disabled'
    }
  }
}

resource amlComputeInstance 'Microsoft.MachineLearningServices/workspaces/computes@2023-04-01' = {
  parent: amlWorkspace
  name: amlComputeInstanceName
  location: location
  properties: {
    computeType: 'ComputeInstance'
    properties: {
      vmSize: 'Standard_DS1_v2'
      schedules: {
        computeStartStop: [
          {
            action: 'Stop'
            status: 'Enabled'
            triggerType: 'Cron'
            cron: {
              expression: '0 11 * * *'
              startTime: triggerStartDateUtc
              timeZone: 'UTC'
            }
          }
        ]
      }
    }
  }
}

resource anomalyDetector 'Microsoft.CognitiveServices/accounts@2023-05-01' = {
  name: anomalyDetectorName
  location: anomalyDetectorLocation
  kind: 'AnomalyDetector'
  tags: tags
  sku: {
    name: 'F0'
  }
  properties: {
    customSubDomainName: anomalyDetectorName
    publicNetworkAccess: 'Enabled'
  }
}

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: appInsightsName
  location: location
  kind: 'web'
  tags: tags
  properties: {
    Application_Type: 'web'
  }
}

resource functionPlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: functionPlanName
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: 'Y1'
    tier: 'Dynamic'
  }
  properties: {
    reserved: true
  }
}

resource functionApp 'Microsoft.Web/sites@2023-12-01' = {
  name: functionAppName
  location: location
  tags: tags
  kind: 'functionapp,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: functionPlan.id
    httpsOnly: true
    clientAffinityEnabled: false
    siteConfig: {
      linuxFxVersion: 'Python|3.11'
      minTlsVersion: '1.2'
      cors: {
        allowedOrigins: [
          expectedStaticWebAppOrigin
          'http://localhost:3000'
        ]
        supportCredentials: false
      }
      appSettings: [
        {
          name: 'AzureWebJobsStorage'
          value: storageConnectionString
        }
        {
          name: 'FUNCTIONS_EXTENSION_VERSION'
          value: '~4'
        }
        {
          name: 'FUNCTIONS_WORKER_RUNTIME'
          value: 'python'
        }
        {
          name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
          value: appInsights.properties.ConnectionString
        }
        {
          name: 'WEBSITE_RUN_FROM_PACKAGE'
          value: '1'
        }
      ]
    }
  }
}

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    tenantId: tenant().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    accessPolicies: []
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    enableRbacAuthorization: false
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    publicNetworkAccess: 'Enabled'
  }
}

resource keyVaultFunctionPolicy 'Microsoft.KeyVault/vaults/accessPolicies@2023-07-01' = {
  parent: keyVault
  name: 'add'
  properties: {
    accessPolicies: [
      {
        tenantId: tenant().tenantId
        objectId: functionApp.identity.principalId
        permissions: {
          secrets: [
            'get'
            'list'
          ]
        }
      }
    ]
  }
}

resource kvStorageConnSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'STORAGE-CONNECTION-STRING'
  properties: {
    value: storageConnectionString
  }
  dependsOn: [
    keyVaultFunctionPolicy
  ]
}

resource kvAnomalyKeySecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'ANOMALY-DETECTOR-KEY'
  properties: {
    value: listKeys(anomalyDetector.id, '2023-05-01').key1
  }
}

resource kvAnomalyEndpointSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'ANOMALY-DETECTOR-ENDPOINT'
  properties: {
    value: anomalyDetector.properties.endpoint
  }
}

resource kvAmlSubscriptionSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'AML-SUBSCRIPTION-ID'
  properties: {
    value: amlSubscriptionId
  }
}

resource kvAmlRgSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'AML-RESOURCE-GROUP'
  properties: {
    value: resourceGroup().name
  }
}

resource kvAmlWsSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'AML-WORKSPACE-NAME'
  properties: {
    value: amlWorkspace.name
  }
}

resource staticWebApp 'Microsoft.Web/staticSites@2023-12-01' = {
  name: staticWebAppName
  location: staticWebAppLocation
  tags: tags
  sku: {
    name: 'Free'
    tier: 'Free'
  }
  properties: empty(staticWebAppSourceUrl) ? {} : {
    repositoryUrl: staticWebAppSourceUrl
    branch: staticWebAppBranch
    buildProperties: {
      appLocation: '/frontend'
      apiLocation: ''
      outputLocation: '.next'
    }
  }
}

output storageAccountOutput string = storageAccount.name
output dataFactoryOutput string = dataFactory.name
output amlWorkspaceOutput string = amlWorkspace.name
output anomalyDetectorEndpointOutput string = anomalyDetector.properties.endpoint
output functionAppUrlOutput string = 'https://${functionApp.name}.azurewebsites.net'
output keyVaultOutput string = keyVault.name
output staticWebAppOutput string = staticWebApp.name
output staticWebAppExpectedOriginOutput string = expectedStaticWebAppOrigin
