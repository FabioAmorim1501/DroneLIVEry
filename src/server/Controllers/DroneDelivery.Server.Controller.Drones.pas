unit DroneDelivery.Server.Controller.Drones;

interface

uses
  Horse, System.JSON, System.SysUtils,
  DroneDelivery.Domain.Entities,
  DroneDelivery.Server.Repository.Drone;

procedure Registry;

implementation

function GetJsonDouble(Obj: TJSONObject; const Key: string; Def: Double = 0): Double;
var Val: TJSONValue;
begin
  Val := Obj.GetValue(Key);
  if Assigned(Val) and (Val is TJSONNumber) then Result := (Val as TJSONNumber).AsDouble
  else Result := Def;
end;

function GetJsonString(Obj: TJSONObject; const Key: string; Def: string = ''): string;
var Val: TJSONValue;
begin
  Val := Obj.GetValue(Key);
  if Assigned(Val) and (Val is TJSONString) then Result := Val.Value
  else Result := Def;
end;

procedure GetDrones(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LRepo: TRepositoryDrone;
  LList: TArray<TDroneEntity>;
  LArray: TJSONArray;
  I: Integer;
  LObj: TJSONObject;
begin
  try
    LRepo := TRepositoryDrone.Create;
    try
      LList := LRepo.GetAll;
      LArray := TJSONArray.Create;
      for I := 0 to High(LList) do
      begin
        LObj := TJSONObject.Create;
        LObj.AddPair('id', LList[I].Id);
        LObj.AddPair('name', LList[I].Nome);
        LObj.AddPair('max_payload_kg', TJSONNumber.Create(LList[I].PayloadMaximo));
        LObj.AddPair('max_range_km', TJSONNumber.Create(LList[I].AutonomiaKm));
        LObj.AddPair('battery_wh', TJSONNumber.Create(LList[I].BatteryWh));
        LObj.AddPair('speed_kmh', TJSONNumber.Create(LList[I].VelocidadeKmH));
        LObj.AddPair('image_url', LList[I].ImageUrl);
        LObj.AddPair('status', LList[I].Status);
        LArray.AddElement(LObj);
        LList[I].Free;
      end;
      Res.Status(200).ContentType('application/json').Send(LArray);
    finally
      LRepo.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('Internal Server Error: ', E.Message);
      Res.Status(500).Send('{"error": "Internal Server Error"}');
    end;
  end;
end;

procedure PostDrone(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LRepo: TRepositoryDrone;
  LDrone: TDroneEntity;
  LBody: TJSONObject;
  LObj: TJSONObject;
begin
  try
    LBody := Req.Body<TJSONObject>;
    if not Assigned(LBody) then begin Res.Status(400); Exit; end;
    
    if (GetJsonDouble(LBody, 'max_payload_kg') < 0) or
       (GetJsonDouble(LBody, 'max_range_km') < 0) or
       (GetJsonDouble(LBody, 'battery_wh') < 0) or
       (GetJsonDouble(LBody, 'speed_kmh') < 0) then
    begin
      Res.Status(400).Send('{"error": "Drone metrics cannot be negative"}');
      Exit;
    end;

    LDrone := TDroneEntity.Create;
    try
      LDrone.Id := GetJsonString(LBody, 'id', TGUID.NewGuid.ToString.Replace('{','').Replace('}','').Replace('-','').Substring(0, 24));
      LDrone.Nome := GetJsonString(LBody, 'name', 'Drone Sem Nome');
      LDrone.PayloadMaximo := GetJsonDouble(LBody, 'max_payload_kg');
      LDrone.AutonomiaKm := GetJsonDouble(LBody, 'max_range_km');
      LDrone.BatteryWh := GetJsonDouble(LBody, 'battery_wh');
      LDrone.VelocidadeKmH := GetJsonDouble(LBody, 'speed_kmh');
      LDrone.ImageUrl := GetJsonString(LBody, 'image_url');
      LDrone.Status := GetJsonString(LBody, 'status', 'available');

      LRepo := TRepositoryDrone.Create;
      try
        LRepo.Insert(LDrone);
        LObj := TJSONObject.Create;
        try
          LObj.AddPair('message', 'Drone Criado Localmente');
          LObj.AddPair('id', LDrone.Id);
          Res.Status(201).ContentType('application/json').Send(LObj.ToJSON);
        finally
          LObj.Free;
        end;
      finally
        LRepo.Free;
      end;
    finally
      LDrone.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('Internal Server Error: ', E.Message);
      Res.Status(500).Send('{"error": "Internal Server Error"}');
    end;
  end;
end;

procedure GetDroneById(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LRepo: TRepositoryDrone;
  LDrone: TDroneEntity;
  LObj: TJSONObject;
begin
  try
    LRepo := TRepositoryDrone.Create;
    try
      LDrone := LRepo.GetById(Req.Params['drone_id']);
      try
        if Assigned(LDrone) then
        begin
          LObj := TJSONObject.Create;
          LObj.AddPair('id', LDrone.Id);
          LObj.AddPair('name', LDrone.Nome);
          LObj.AddPair('max_payload_kg', TJSONNumber.Create(LDrone.PayloadMaximo));
          LObj.AddPair('max_range_km', TJSONNumber.Create(LDrone.AutonomiaKm));
          LObj.AddPair('battery_wh', TJSONNumber.Create(LDrone.BatteryWh));
          LObj.AddPair('speed_kmh', TJSONNumber.Create(LDrone.VelocidadeKmH));
          LObj.AddPair('image_url', LDrone.ImageUrl);
          LObj.AddPair('status', LDrone.Status);
          Res.Status(200).ContentType('application/json').Send(LObj);
        end
        else
        begin
          LObj := TJSONObject.Create;
          try
            LObj.AddPair('error', 'Drone não encontrado no BD Local');
            Res.Status(404).ContentType('application/json').Send(LObj.ToJSON);
          finally
            LObj.Free;
          end;
        end;
      finally
        if Assigned(LDrone) then LDrone.Free;
      end;
    finally
      LRepo.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('Internal Server Error: ', E.Message);
      Res.Status(500).Send('{"error": "Internal Server Error"}');
    end;
  end;
end;

procedure PutDrone(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LRepo: TRepositoryDrone;
  LDrone: TDroneEntity;
  LBody: TJSONObject;
begin
  try
    LBody := Req.Body<TJSONObject>;
    if not Assigned(LBody) then begin Res.Status(400); Exit; end;

    LRepo := TRepositoryDrone.Create;
    try
      LDrone := LRepo.GetById(Req.Params['drone_id']);
      if Assigned(LDrone) then
      begin
        try
          LDrone.Nome := GetJsonString(LBody, 'name', LDrone.Nome);
          LDrone.PayloadMaximo := GetJsonDouble(LBody, 'max_payload_kg', LDrone.PayloadMaximo);
          LDrone.AutonomiaKm := GetJsonDouble(LBody, 'max_range_km', LDrone.AutonomiaKm);
          LDrone.BatteryWh := GetJsonDouble(LBody, 'battery_wh', LDrone.BatteryWh);
          LDrone.VelocidadeKmH := GetJsonDouble(LBody, 'speed_kmh', LDrone.VelocidadeKmH);
          LDrone.ImageUrl := GetJsonString(LBody, 'image_url', LDrone.ImageUrl);
          LDrone.Status := GetJsonString(LBody, 'status', LDrone.Status);

          if (LDrone.PayloadMaximo < 0) or (LDrone.AutonomiaKm < 0) or (LDrone.BatteryWh < 0) or (LDrone.VelocidadeKmH < 0) then
          begin
            Res.Status(400).Send('{"error": "Drone metrics cannot be negative"}');
            Exit;
          end;

          LRepo.Update(LDrone);

          var LResObj := TJSONObject.Create;
          try
            LResObj.AddPair('message', 'Drone Atualizado no BD');
            Res.Status(200).ContentType('application/json').Send(LResObj.ToJSON);
          finally
            LResObj.Free;
          end;
        finally
          LDrone.Free;
        end;
      end
      else
      begin
        var LResErr := TJSONObject.Create;
        try
          LResErr.AddPair('error', 'Drone não encontrado');
          Res.Status(404).ContentType('application/json').Send(LResErr.ToJSON);
        finally
          LResErr.Free;
        end;
      end;
    finally
      LRepo.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('Internal Server Error: ', E.Message);
      Res.Status(500).Send('{"error": "Internal Server Error"}');
    end;
  end;
end;

procedure DeleteDrone(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LRepo: TRepositoryDrone;
begin
  try
    LRepo := TRepositoryDrone.Create;
    try
      LRepo.Delete(Req.Params['drone_id']);
      var LResObj := TJSONObject.Create;
      try
        LResObj.AddPair('message', 'Drone Deletado do BD');
        Res.Status(200).ContentType('application/json').Send(LResObj.ToJSON);
      finally
        LResObj.Free;
      end;
    finally
      LRepo.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('Internal Server Error: ', E.Message);
      Res.Status(500).Send('{"error": "Internal Server Error"}');
    end;
  end;
end;

procedure GetDronePricing(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDist: string;
  LDistVal: Double;
  LPrice: Double;
  LObj: TJSONObject;
begin
  try
    LDist := Req.Query['distance_km'];
    LDist := StringReplace(LDist, ',', '.', [rfReplaceAll]);
    LDistVal := StrToFloatDef(LDist, 0.0);

    if LDistVal < 0 then
    begin
      Res.Status(400).Send('{"error": "Distance must be a non-negative value"}');
      Exit;
    end;

    // Algoritmo nativo de cálculo substituindo o servidor remoto!
    // Preço Base R$ 10 + R$ 2.50 por Km
    LPrice := 10.0 + (LDistVal * 2.50);

    LObj := TJSONObject.Create;
    try
      LObj.AddPair('distance_km', TJSONNumber.Create(LDistVal));
      LObj.AddPair('estimated_price', TJSONNumber.Create(LPrice));
      Res.Status(200).ContentType('application/json').Send(LObj.ToJSON);
    finally
      LObj.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('Internal Server Error: ', E.Message);
      Res.Status(500).Send('{"error": "Internal Server Error"}');
    end;
  end;
end;

procedure Registry;
begin
  THorse.Get('/drones', GetDrones);
  THorse.Post('/drones', PostDrone);
  THorse.Get('/drones/:drone_id', GetDroneById);
  THorse.Put('/drones/:drone_id', PutDrone);
  THorse.Delete('/drones/:drone_id', DeleteDrone);
  THorse.Get('/drones/:drone_id/pricing', GetDronePricing);
end;

end.
