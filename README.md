## Contexto
Esta POC serve para entender um bug no repo DebugSwift que fazia com que chamadas feitas pela biblioteca de rede Alamofire, quando feitas junto com um certificado do cliente, davam erro HTTP, mas quando desabilitava o DebugSwift, as requisições davam sucesso.

## Conclusões
URLSessionDelegateRegistry.shared.register funciona mas não elimina o problema original, que é o servidor não enxergar a credencial do .authenticate(with:) do Alamofire, porque a request não repassa as credenciais do Alamofire para o DebugSwift. Isso faz com que o dev dependa de implementar o delegate, pois sem ele não funciona

## Solução
