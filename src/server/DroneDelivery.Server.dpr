program DroneDelivery.Server;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  Horse,
  Horse.CORS,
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
  LCorsOrigin := GetEnvironmentVariable('CORS_ALLOWED_ORIGIN');
  if LCorsOrigin = '' then
    LCorsOrigin := 'http://localhost:8080';

  // Middlewares
  THorse.Use(Cors(LCorsOrigin));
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
