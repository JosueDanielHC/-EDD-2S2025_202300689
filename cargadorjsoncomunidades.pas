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

  // Asegurar que las estructuras globales estén inicializadas
  try
    InicializarSistemaComunidades;
  except
    on E: Exception do
    begin
      ShowMessage('Error inicializando sistema de comunidades: ' + E.Message);
      Exit;
    end;
  end;

  // Verificar que la lista global de usuarios exista
  if not Assigned(GlobalListaUsuariosComunidad) then
  begin
    ShowMessage('Error interno: GlobalListaUsuariosComunidad no está inicializada.');
    Exit;
  end;

  try
    // Leer archivo JSON
    if not FileExists(NombreArchivo) then
    begin
      ShowMessage('Archivo no encontrado: ' + NombreArchivo);
      Exit;
    end;

    FlujoArchivo := TFileStream.Create(NombreArchivo, fmOpenRead or fmShareDenyNone);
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
      // Soportar tanto objeto como arreglo en la raíz (tu JSON tiene { "usuarios": [...] })
      if DatosJSON is TJSONObject then
      begin
        ObjetoJSON := TJSONObject(DatosJSON);
        ArregloUsuarios := nil;
        try
          ArregloUsuarios := ObjetoJSON.Arrays['usuarios'];
        except
          ArregloUsuarios := nil;
        end;

        if ArregloUsuarios <> nil then
        begin
          for i := 0 to ArregloUsuarios.Count - 1 do
          begin
            ObjetoUsuario := TJSONObject(ArregloUsuarios[i]);

            // Seguridad: proteger posibles claves faltantes, usar Get con valores por defecto
            try
              GlobalListaUsuariosComunidad.AgregarUsuario(
                ObjetoUsuario.Get('id', 0),
                ObjetoUsuario.Get('nombre', ''),
                ObjetoUsuario.Get('usuario', ''),
                ObjetoUsuario.Get('email', ''),
                ObjetoUsuario.Get('telefono', ''),
                ObjetoUsuario.Get('password', '')
              );
            except
              on E: Exception do
              begin
                // Si ocurre problema con un usuario, notificamos y continuamos con los demás
                ShowMessage('Error agregando usuario del JSON en índice ' + IntToStr(i) + ': ' + E.Message);
              end;
            end;
          end; // for

          ShowMessage('Carga masiva exitosa. ' + IntToStr(ArregloUsuarios.Count) + ' usuarios procesados.');
          Result := True;
        end
        else
        begin
          ShowMessage('El JSON no contiene el arreglo "usuarios" o está vacío.');
        end;
      end
      else
      begin
        ShowMessage('Formato JSON inesperado. Se esperaba un objeto con clave "usuarios".');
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

