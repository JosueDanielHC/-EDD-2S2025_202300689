unit CargadorJSONComunidades;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, fpjson, jsonparser, GlobalComunidades;

function CargarUsuariosDesdeJSON(NombreArchivo: String): Boolean;

implementation

function CargarUsuariosDesdeJSON(NombreArchivo: String): Boolean;
var
  DatosJSON: TJSONData;           // JSONData -> DatosJSON
  ObjetoJSON: TJSONObject;        // JSONObject -> ObjetoJSON
  ArregloUsuarios: TJSONArray;    // UsersArray -> ArregloUsuarios
  ObjetoUsuario: TJSONObject;     // UserObject -> ObjetoUsuario
  ContenidoArchivo: String;       // FileContent -> ContenidoArchivo
  FlujoArchivo: TFileStream;      // FileStream -> FlujoArchivo
  i: Integer;
begin
  Result := False;
  ContenidoArchivo := '';

  try
    // Leer archivo JSON
    if not FileExists(NombreArchivo) then
    begin
      ShowMessage('Archivo no encontrado: ' + NombreArchivo);
      Exit;
    end;

    FlujoArchivo := TFileStream.Create(NombreArchivo, fmOpenRead);
    try
      SetLength(ContenidoArchivo, FlujoArchivo.Size);
      if FlujoArchivo.Size > 0 then
        FlujoArchivo.ReadBuffer(ContenidoArchivo[1], FlujoArchivo.Size);
    finally
      FlujoArchivo.Free;
    end;

    // Procesar JSON
    DatosJSON := GetJSON(ContenidoArchivo);
    try
      if DatosJSON is TJSONObject then
      begin
        ObjetoJSON := TJSONObject(DatosJSON);
        ArregloUsuarios := ObjetoJSON.Arrays['usuarios'];  // 'usuarios' se mantiene igual (es del JSON)

        if ArregloUsuarios <> nil then
        begin
          for i := 0 to ArregloUsuarios.Count - 1 do
          begin
            ObjetoUsuario := TJSONObject(ArregloUsuarios[i]);

            // Agregar usuario a la lista (CAMBIO PRINCIPAL: usa la variable global directamente)
            GlobalListaUsuariosComunidad.AgregarUsuario(
              ObjetoUsuario.Get('id', 0),
              ObjetoUsuario.Get('nombre', ''),
              ObjetoUsuario.Get('usuario', ''),
              ObjetoUsuario.Get('email', ''),
              ObjetoUsuario.Get('telefono', ''),
              ObjetoUsuario.Get('password', '')
            );
          end;

          ShowMessage('Carga masiva exitosa. ' + IntToStr(ArregloUsuarios.Count) + ' usuarios cargados.');
          Result := True;
        end;
      end;
    finally
      DatosJSON.Free;
    end;
  except
    on E: Exception do
    begin
      ShowMessage('Error al cargar JSON: ' + E.Message);
    end;
  end;
end;


end.

