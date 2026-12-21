// param customDomain string = 'testapp.mycustomdomain.net'
param managedEnvironmentName string = 'managedEnvironment-karo-aca'
// param managedCertName string = 'managed-cert-single-bicep'
param containerAppName string = 'sampleapp1'
param acrName string = 'crkaroaca'
@secure()
param imageToDeploy string
param branchversion string

//Used for redeploying the container app
param utcValue string = utcNow()

resource umi 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-07-31-preview' existing = {
  name: 'umi-karo-aca'
}
resource existingManagedEnvironment 'Microsoft.App/managedEnvironments@2024-10-02-preview' existing = {
  name: managedEnvironmentName
  scope: resourceGroup()
}

resource acr 'Microsoft.ContainerRegistry/registries@2024-11-01-preview' existing = {
  name: acrName
}

resource containerApp 'Microsoft.App/containerApps@2024-10-02-preview' = {
  name: containerAppName
  location: resourceGroup().location
  properties: {
    managedEnvironmentId: existingManagedEnvironment.id
    configuration: {
      ingress: {
        external: true
        targetPort: 80
//        customDomains: branchversion == 'prod' ? [
//          {
//            name: customDomain
//            bindingType: 'SniEnabled'
//            certificateId: '${existingManagedEnvironment.id}/certificates/${managedCertName}'
//          }
//        ] : []
      }
      registries: [
        {
          server: acr.properties.loginServer
          identity: umi.id
        }
      ]
    }
    template: {
      containers: [
        {
          name: containerAppName
          image: imageToDeploy
          resources: {
            cpu: json('0.5')
            memory: '1.0Gi'
          }
          env: [
            {
              name: 'id'
              value: utcValue
            }
            {
              name: 'DOCKER_REGISTRY_SERVER_URL'
              value: acr.properties.loginServer
            }
          ]
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 2
      }
    }
  }
}

output environmentName string = branchversion

// CustomDomain = 'testapp.mycustomdomain.net'
// managedCertName = 'managed-cert-single-bicep'
