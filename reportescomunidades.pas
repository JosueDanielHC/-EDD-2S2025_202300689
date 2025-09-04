unit reportescomunidades;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, Process, ListaComunidades, ListaUsuariosComunidad, GlobalComunidades;

procedure GenerarReporteComunidades();

implementation

// Crea la carpeta si no existe
procedure CrearCarpetaSiNoExiste(const Ruta: string);
begin
  if not DirectoryExists(Ruta) then
    ForceDirectories(Ruta);
end;

// Escapa marcas para etiquetas DOT
function EscapeLabel(const S: string): string;
begin
  Result := StringReplace(S, '"', '\"', [rfReplaceAll]);
  Result := StringReplace(Result, #13#10, '\n', [rfReplaceAll]);
  Result := StringReplace(Result, #10, '\n', [rfReplaceAll]);
  Result := StringReplace(Result, #13, '\n', [rfReplaceAll]);
end;

procedure GenerarReporteComunidades();
var
  OutputDir, DotFile, PngFile: string;
  SL: TStringList;
  ComActual: PComunidad;
  MiembroActual: PMiembro;
  PrevComNode: string;
  ComNode, FirstUserNode, PrevUserNode, CurUserNode: string;
  Proc: TProcess;
begin
  // Ruta base solicitada por el usuario
  OutputDir := '/home/edd/Desktop/[EDD]2S2025_202300689_2/REPORTES -COMUNIDADES';

  try
    CrearCarpetaSiNoExiste(OutputDir);
  except
    on E: Exception do
    begin
      ShowMessage('Error creando carpeta: ' + E.Message);
      Exit;
    end;
  end;

  DotFile := IncludeTrailingPathDelimiter(OutputDir) + 'comunidades.dot';
  PngFile := IncludeTrailingPathDelimiter(OutputDir) + 'comunidades.png';

  SL := TStringList.Create;
  try
    // Cabecera DOT
    SL.Add('digraph Comunidades {');
    SL.Add('  rankdir=LR;');
    SL.Add('  splines=ortho;');
    SL.Add('  node [fontname="Arial"];');
    SL.Add('');

    PrevComNode := '';

    // Recorremos la lista de comunidades global
    if (Assigned(GlobalListaComunidades)) and (GlobalListaComunidades.Primera <> nil) then
    begin
      ComActual := GlobalListaComunidades.Primera;
      while ComActual <> nil do
      begin
        // Nodo que representa la "cabecera" de la comunidad
        ComNode := Format('comunidad_%d', [ComActual^.Id]);
        SL.Add(Format('  %s [label="%s\n(ID: %d)", shape=box, style=filled];', [ComNode, EscapeLabel(ComActual^.Nombre), ComActual^.Id]));

        // Si existe comunidad previa, enlazar hacia la derecha
        if PrevComNode <> '' then
          SL.Add(Format('  %s -> %s [dir=forward];', [PrevComNode, ComNode]));

        // Recorremos los miembros (usuarios) de la comunidad y los enlazamos hacia abajo
        if (ComActual^.ListaMiembros <> nil) and (ComActual^.ListaMiembros^.Primero <> nil) then
        begin
          MiembroActual := ComActual^.ListaMiembros^.Primero;
          PrevUserNode := '';
          FirstUserNode := '';

          while MiembroActual <> nil do
          begin
            // Crear un identificador único por usuario por comunidad
            CurUserNode := Format('usuario_%d_%d', [ComActual^.Id, MiembroActual^.Id]);
            SL.Add(Format('  %s [label="%s", shape=oval];', [CurUserNode, EscapeLabel(MiembroActual^.Email)]));

            // Si es el primer usuario, crear la flecha desde la cabecera hacia abajo
            if PrevUserNode = '' then
            begin
              SL.Add(Format('  %s -> %s [minlen=2];', [ComNode, CurUserNode]));
              FirstUserNode := CurUserNode;
            end
            else
            begin
              // Enlazar el usuario anterior hacia este (flecha hacia abajo en la lista)
              SL.Add(Format('  %s -> %s [minlen=1];', [PrevUserNode, CurUserNode]));
            end;

            PrevUserNode := CurUserNode;
            MiembroActual := MiembroActual^.Siguiente;
          end;
        end;

        PrevComNode := ComNode;
        ComActual := ComActual^.Siguiente;
      end;
    end
    else
    begin
      SL.Add('  // No hay comunidades registradas');
    end;

    SL.Add('}');

    // Guardar .dot
    try
      SL.SaveToFile(DotFile);
    except
      on E: Exception do
      begin
        ShowMessage('Error guardando el archivo .dot: ' + E.Message);
        SL.Free;
        Exit;
      end;
    end;

    // Intentar convertir .dot a .png usando graphviz (dot)
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := 'dot';
      Proc.Parameters.Add('-Tpng');
      Proc.Parameters.Add(DotFile);
      Proc.Parameters.Add('-o');
      Proc.Parameters.Add(PngFile);
      Proc.Options := Proc.Options + [poWaitOnExit];

      try
        Proc.Execute;
      except
        on E: Exception do
        begin
          ShowMessage('No se pudo ejecutar "dot". Asegúrate de tener Graphviz instalado. Error: ' + E.Message);
          SL.Free;
          Proc.Free;
          Exit;
        end;
      end;

      // Si llegamos aquí, la conversión fue (probablemente) exitosa
      ShowMessage('Reporte generado correctamente:'#13#10 + DotFile + #13#10 + PngFile);

    finally
      Proc.Free;
    end;

  finally
    SL.Free;
  end;
end;

end.


