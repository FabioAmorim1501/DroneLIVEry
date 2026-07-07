program DroneDelivery.Server;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  Horse,
  Horse.Jhonson, // Equivalente moderno ao JHose (JSON middleware para Horse)
  DataSet.Serialize,
  DroneDelivery.Server.Controller.Drones in 'Controllers\DroneDelivery.Server.Controller.Drones.pas',
  DroneDelivery.Server.Controller.Locations in 'Controllers\DroneDelivery.Server.Controller.Locations.pas',
  DroneDelivery.Server.Controller.Catalogue in 'Controllers\DroneDelivery.Server.Controller.Catalogue.pas',
  DroneDelivery.Server.Controller.Rotas in 'Controllers\DroneDelivery.Server.Controller.Rotas.pas',
  DroneDelivery.Server.Service.Rotas in 'Services\DroneDelivery.Server.Service.Rotas.pas',
  DroneDelivery.Server.Repository.Drone in 'Repositories\DroneDelivery.Server.Repository.Drone.pas',
  DroneDelivery.Server.Repository.Location in 'Repositories\DroneDelivery.Server.Repository.Location.pas',
  DroneDelivery.Server.Provider.Connection in 'Providers\DroneDelivery.Server.Provider.Connection.pas';

var
  LCorsOrigin: string;
begin
  // Configurar CORS
  LCorsOrigin := GetEnvironmentVariable('API_ALLOWED_ORIGIN');
  if LCorsOrigin = '' then
    LCorsOrigin := 'http://localhost:3000'; // Fallback local seguro

  // Middlewares
  THorse.Use(
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    begin
      Res.RawWebResponse.SetCustomHeader('Access-Control-Allow-Origin', LCorsOrigin);
      Res.RawWebResponse.SetCustomHeader('Access-Control-Allow-Methods', 'GET, PUT, POST, DELETE, OPTIONS');
      Res.RawWebResponse.SetCustomHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
      Res.RawWebResponse.SetCustomHeader('Access-Control-Max-Age', '86400');

      if Req.RawWebRequest.Method = 'OPTIONS' then
      begin
        Res.Status(204);
        Exit;
      end;

      Next;
    end);
  THorse.Use(Jhonson());

  // Registrar Controllers / Endpoints
  // IMPORTANTE: /catalogue deve ser registrado ANTES de /drones/:drone_id
  DroneDelivery.Server.Controller.Catalogue.Registry;
  DroneDelivery.Server.Controller.Locations.Registry;
  DroneDelivery.Server.Controller.Drones.Registry;
  DroneDelivery.Server.Controller.Rotas.Registry;

  Writeln('Servidor DroneDelivery rodando na porta 9000...');
  THorse.Listen(9000);
end.
