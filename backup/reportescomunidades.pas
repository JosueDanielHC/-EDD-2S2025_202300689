unit reportescomunidades;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

procedure GenerarReporteComunidades;

implementation

uses
  GlobalComunidades, ListaComunidades, Dialogs, Process;

procedure AsegurarCarpeta(const Ruta: string);
begin
  if not DirectoryExists(Ruta) then
    ForceDirectories(Ruta);
end;

function NodoSeguroEtiqueta(const S: string): string;
begin
  Result := StringReplace(S, '"', '\"', [rfReplaceAll]);
end;

procedure GenerarReporteComunidades;
var
  rutaBase, rutaDot, rutaPng: string;
  sl: TStringList;
  com: PComunidad;
  miembro: PMiembro;
  nombreComNodo, nombreMiNodo: string;
  listaComNodos: TStringList;
  dotExe: string;
  proc: TProcess;

  rankLine: string;
  i: Integer;

  primeroMiNodo: string;
  anteriorMiNodo: string;
begin
  rutaBase := ExtractFilePath(ParamStr(0)) + 'Root-Reportes' + DirectorySeparator;
  AsegurarCarpeta(rutaBase);

  rutaDot := rutaBase + 'comunidades.dot';
  rutaPng := rutaBase + 'comunidades.png';

  sl := TStringList.Create;
  listaComNodos := TStringList.Create;
  try
    // Cabecera DOT
    sl.Add('digraph Comunidades {');
    sl.Add('  graph [splines=true, overlap=false];');
    sl.Add('  rankdir=LR;');
    sl.Add('  node [shape=box, fontname="Helvetica"];');
    sl.Add('');

    // Nodos de comunidades
    com := GlobalListaComunidades.Primera;
    while com <> nil do
    begin
      nombreComNodo := Format('com_%d', [com^.Id]);
      listaComNodos.Add(nombreComNodo);
      sl.Add(Format('  %s [label="%s", style=filled, fillcolor="#bfe9f5", fontsize=12];',
        [nombreComNodo, NodoSeguroEtiqueta(com^.Nombre)]));
      com := com^.Siguiente;
    end;

    sl.Add('');

    // Rank same para comunidades
    if listaComNodos.Count > 0 then
    begin
      rankLine := '  { rank = same; ';
      for i := 0 to listaComNodos.Count - 1 do
        rankLine := rankLine + listaComNodos[i] + '; ';
      rankLine := rankLine + '}';
      sl.Add(rankLine);
      sl.Add('');
    end;

    // Conexión entre comunidades
    com := GlobalListaComunidades.Primera;
    while com <> nil do
    begin
      if com^.Siguiente <> nil then
        sl.Add(Format('  com_%d -> com_%d [arrowhead=vee];', [com^.Id, com^.Siguiente^.Id]));
      com := com^.Siguiente;
    end;

    sl.Add('');

    // Nodos de miembros por comunidad
    com := GlobalListaComunidades.Primera;
    while com <> nil do
    begin
      miembro := com^.ListaMiembros^.Primero;
      if miembro <> nil then
      begin
        primeroMiNodo := '';
        anteriorMiNodo := '';
        while miembro <> nil do
        begin
          nombreMiNodo := Format('m_%d_%d', [com^.Id, miembro^.Id]);
          sl.Add(Format('  %s [label="%s", style=filled, fillcolor="#fff7d6", fontsize=10];',
            [nombreMiNodo, NodoSeguroEtiqueta(miembro^.Email)]));

          if primeroMiNodo = '' then
          begin
            sl.Add(Format('  com_%d -> %s [arrowhead=vee];', [com^.Id, nombreMiNodo]));
            primeroMiNodo := nombreMiNodo;
          end
          else
          begin
            sl.Add(Format('  %s -> %s [arrowhead=vee];', [anteriorMiNodo, nombreMiNodo]));
          end;

          anteriorMiNodo := nombreMiNodo;
          miembro := miembro^.Siguiente;
        end;
      end;
      com := com^.Siguiente;
    end;

    sl.Add('}');
    sl.SaveToFile(rutaDot);

  finally
    sl.Free;
    listaComNodos.Free;
  end;

  // Generar PNG con Graphviz
  dotExe := 'dot';
  proc := TProcess.Create(nil);
  try
    proc.Executable := dotExe;
    proc.Parameters.Add('-Tpng');
    proc.Parameters.Add(rutaDot);
    proc.Parameters.Add('-o');
    proc.Parameters.Add(rutaPng);
    proc.Options := proc.Options + [poWaitOnExit, poNoConsole];
    try
      proc.Execute;
      if proc.ExitStatus = 0 then
        ShowMessage('Reporte generado correctamente: ' + rutaPng)
      else
        ShowMessage('dot finalizó con código ' + IntToStr(proc.ExitStatus) +
          '. DOT guardado en: ' + rutaDot);
    except
      on E: Exception do
        ShowMessage('Error al ejecutar dot. DOT guardado en: ' + rutaDot +
          sLineBreak + 'Error: ' + E.Message);
    end;
  finally
    proc.Free;
  end;
end;

end.

