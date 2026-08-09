unit DroneDelivery.Server.Controller.Locations;

interface

uses
  Horse, System.JSON, System.SysUtils,
  DroneDelivery.Domain.Entities,
  DroneDelivery.Server.Repository.Location;

procedure Registry;

implementation

procedure GetHangar(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LRepo: TRepositoryLocation;
  LLocal: TLocalEntity;
  LObj: TJSONObject;
begin
  LRepo := TRepositoryLocation.Create;
  try
    // Busca a ID fixa da BaseModel seedada no BD
    LLocal := LRepo.GetById('base_hangar_01');
    if Assigned(LLocal) then
    begin
      try
        LObj := TJSONObject.Create;
        LObj.AddPair('id', LLocal.Id);
        LObj.AddPair('name', LLocal.Nome);
        LObj.AddPair('latitude', TJSONNumber.Create(LLocal.Latitude));
        LObj.AddPair('longitude', TJSONNumber.Create(LLocal.Longitude));
        LObj.AddPair('type', 'base');
        Res.Status(200).ContentType('application/json').Send(LObj);
      finally
        LLocal.Free;
      end;
    end
    else
    begin
      LObj := TJSONObject.Create;
      try
        LObj.AddPair('error', 'Hangar Base não encontrado no BD');
        Res.Status(404).ContentType('application/json').Send(LObj.ToJSON);
      finally
        LObj.Free;
      end;
    end;
  finally
    LRepo.Free;
  end;
end;

procedure PutHangar(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LRepo: TRepositoryLocation;
  LLocal: TLocalEntity;
  LBody: TJSONObject;
begin
  try
    LBody := Req.Body<TJSONObject>;
    if not Assigned(LBody) then begin Res.Status(400); Exit; end;
    
    LRepo := TRepositoryLocation.Create;
    try
      LLocal := LRepo.GetById('base_hangar_01');
      if not Assigned(LLocal) then
      begin
        // Se por algum motivo deletaram do BD, recria automático
        LLocal := TLocalEntity.Create;
        try
          LLocal.Id := 'base_hangar_01';
          LLocal.Tipo := ltBase;

          if Assigned(LBody.GetValue('name')) then LLocal.Nome := LBody.GetValue('name').Value;
          if Assigned(LBody.GetValue('latitude')) then LLocal.Latitude := StrToFloatDef(LBody.GetValue('latitude').Value.Replace('.', ','), 0.0);
          if Assigned(LBody.GetValue('longitude')) then LLocal.Longitude := StrToFloatDef(LBody.GetValue('longitude').Value.Replace('.', ','), 0.0);
          if (LLocal.Latitude = 0) and Assigned(LBody.GetValue('latitude')) then LLocal.Latitude := StrToFloatDef(LBody.GetValue('latitude').Value.Replace(',', '.'), 0.0);
          if (LLocal.Longitude = 0) and Assigned(LBody.GetValue('longitude')) then LLocal.Longitude := StrToFloatDef(LBody.GetValue('longitude').Value.Replace(',', '.'), 0.0);
          LRepo.Insert(LLocal);

          var LResObj := TJSONObject.Create;
          try
            LResObj.AddPair('message', 'Endereço do CD Base Atualizado com Sucesso!');
            Res.Status(200).ContentType('application/json').Send(LResObj.ToJSON);
          finally
            LResObj.Free;
          end;
        finally
          LLocal.Free;
        end;
      end
      else
      begin
        try
          // Atualiza normal
          if Assigned(LBody.GetValue('name')) then LLocal.Nome := LBody.GetValue('name').Value;
          if Assigned(LBody.GetValue('latitude')) then LLocal.Latitude := StrToFloatDef(LBody.GetValue('latitude').Value.Replace('.', ','), 0.0);
          if Assigned(LBody.GetValue('longitude')) then LLocal.Longitude := StrToFloatDef(LBody.GetValue('longitude').Value.Replace('.', ','), 0.0);
          if (LLocal.Latitude = 0) and Assigned(LBody.GetValue('latitude')) then LLocal.Latitude := StrToFloatDef(LBody.GetValue('latitude').Value.Replace(',', '.'), 0.0);
          if (LLocal.Longitude = 0) and Assigned(LBody.GetValue('longitude')) then LLocal.Longitude := StrToFloatDef(LBody.GetValue('longitude').Value.Replace(',', '.'), 0.0);
          LRepo.Update(LLocal);

          var LResObj := TJSONObject.Create;
          try
            LResObj.AddPair('message', 'Endereço do CD Base Atualizado com Sucesso!');
            Res.Status(200).ContentType('application/json').Send(LResObj.ToJSON);
          finally
            LResObj.Free;
          end;
        finally
          LLocal.Free;
        end;
      end;
    finally
      LRepo.Free;
    end;
  except
    on E: Exception do
    begin
      // Do not expose internal exception messages to the client
      Res.Status(500).Send('{"error": "Internal Server Error"}');
    end;
  end;
end;

procedure Registry;
begin
  THorse.Get('/locations/hangar', GetHangar);
  THorse.Put('/locations/hangar', PutHangar);
end;

end.
