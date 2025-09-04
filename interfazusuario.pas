unit InterfazUsuario;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, estructuras,
  reportesusuario;

type
  { TFormInterfazUsuario }
  TFormInterfazUsuario = class(TForm)
    btnBandejadeEntrada: TButton;
    btnEnviarCorreo: TButton;
    btnPapelera: TButton;
    btnProgramarCorreo: TButton;
    btnCorreosProgramados: TButton;
    btnAgregarContacto: TButton;
    btnContactos: TButton;
    btnActualizarPerfil: TButton;
    btnGenerarReportes: TButton; // NUEVO BOTON
    btnVolver: TButton;
    lblUsuario: TLabel;
    procedure btnActualizarPerfilClick(Sender: TObject);
    procedure btnBandejadeEntradaClick(Sender: TObject);
    procedure btnContactosClick(Sender: TObject);
    procedure btnEnviarCorreoClick(Sender: TObject);
    procedure btnPapeleraClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
    procedure btnProgramarCorreoClick(Sender: TObject);
    procedure btnCorreosProgramadosClick(Sender: TObject);
    procedure btnAgregarContactoClick(Sender: TObject);
    procedure btnGenerarReportesClick(Sender: TObject); // NUEVO EVENTO
  private
    FNombreUsuario: string;
    FUsuarioID: Integer;
    FLoginForm: TForm;
  public
    procedure SetLoginForm(aForm: TForm);
    procedure SetNombreUsuario(nombre: string);
    procedure SetUsuarioLogueado(nombre: string; id: Integer);
  end;

var
  FormInterfazUsuario: TFormInterfazUsuario;

implementation

{$R *.lfm}

uses
  InterfazEnviarCorreo, InterfazPapelera, InterfazProgramarCorreo,
  InterfazCorreosProgramados, InterfazAgregarUsuario, InterfazAgregarContacto,
  contactos, InterfazContactos, InterfazBandejadeEntrada, InterfazActualizarPerfil;

procedure TFormInterfazUsuario.SetLoginForm(aForm: TForm);
begin
  FLoginForm := aForm;
end;

procedure TFormInterfazUsuario.SetNombreUsuario(nombre: string);
begin
  FNombreUsuario := nombre;
  lblUsuario.Caption := 'Usuario: ' + FNombreUsuario;
end;

procedure TFormInterfazUsuario.SetUsuarioLogueado(nombre: string; id: Integer);
begin
  FNombreUsuario := nombre;
  FUsuarioID := id;
  lblUsuario.Caption := 'Usuario: ' + FNombreUsuario;
end;

procedure TFormInterfazUsuario.btnVolverClick(Sender: TObject);
begin
  if Assigned(FLoginForm) then
  begin
    FLoginForm.Show;
    Self.Hide;
  end;
end;

// -------------------- Acciones de los botones ya existentes --------------------
procedure TFormInterfazUsuario.btnEnviarCorreoClick(Sender: TObject);
begin
  if not Assigned(FormInterfazEnviarCorreo) then
    FormInterfazEnviarCorreo := TFormInterfazEnviarCorreo.Create(Application);

  FormInterfazEnviarCorreo.SetRemitenteID(FUsuarioID);
  FormInterfazEnviarCorreo.Show;
  Self.Hide;
end;

procedure TFormInterfazUsuario.btnBandejadeEntradaClick(Sender: TObject);
begin
  if not Assigned(FormInterfazBandejadeEntrada) then
    FormInterfazBandejadeEntrada := TFormInterfazBandejadeEntrada.Create(Application);

  FormInterfazBandejadeEntrada.SetUsuarioID(FUsuarioID);
  FormInterfazBandejadeEntrada.CargarCorreosEnTablaPublic;
  FormInterfazBandejadeEntrada.Show;
  Self.Hide;
end;

procedure TFormInterfazUsuario.btnActualizarPerfilClick(Sender: TObject);
var
  actualUsuario: PUsuarioNodo;
begin
  if not Assigned(FormInterfazActualizarPerfil) then
    FormInterfazActualizarPerfil := TFormInterfazActualizarPerfil.Create(Application);

  actualUsuario := ListaUsuariosGlobal.primero;
  while (actualUsuario <> nil) and (actualUsuario^.datos^.id <> FUsuarioID) do
    actualUsuario := actualUsuario^.siguiente;

  if actualUsuario <> nil then
  begin
    FormInterfazActualizarPerfil.EditNombre.Text := actualUsuario^.datos^.nombre;
    FormInterfazActualizarPerfil.EditUsuario.Text := actualUsuario^.datos^.usuario;
    FormInterfazActualizarPerfil.EditCorreo.Text := actualUsuario^.datos^.email;
    FormInterfazActualizarPerfil.EditTelefono.Text := IntToStr(actualUsuario^.datos^.telefono);

    FormInterfazActualizarPerfil.EditNombre.Enabled := False;
    FormInterfazActualizarPerfil.EditCorreo.Enabled := False;
  end;

  FormInterfazActualizarPerfil.Show;
  Self.Hide;
end;

procedure TFormInterfazUsuario.btnContactosClick(Sender: TObject);
begin
  if not Assigned(FormInterfazContactos) then
    FormInterfazContactos := TFormInterfazContactos.Create(Application);

  FormInterfazContactos.SetUsuarioID(FUsuarioID);
  FormInterfazContactos.Show;
  Self.Hide;
end;

procedure TFormInterfazUsuario.btnPapeleraClick(Sender: TObject);
begin
  if not Assigned(FormInterfazPapelera) then
    FormInterfazPapelera := TFormInterfazPapelera.Create(Application);

  FormInterfazPapelera.Show;
  Self.Hide;
end;

procedure TFormInterfazUsuario.btnProgramarCorreoClick(Sender: TObject);
begin
  if not Assigned(FormInterfazProgramarCorreo) then
    FormInterfazProgramarCorreo := TFormInterfazProgramarCorreo.Create(Application);

  FormInterfazProgramarCorreo.SetUsuarioID(FUsuarioID);
  FormInterfazProgramarCorreo.SetUsuarioForm(Self);
  FormInterfazProgramarCorreo.Show;
  Self.Hide;
end;

procedure TFormInterfazUsuario.btnCorreosProgramadosClick(Sender: TObject);
begin
  if not Assigned(FormInterfazCorreosProgramados) then
    FormInterfazCorreosProgramados := TFormInterfazCorreosProgramados.Create(Application);

  FormInterfazCorreosProgramados.SetUsuarioID(FUsuarioID);
  FormInterfazCorreosProgramados.SetUsuarioForm(Self); // 🔹 ahora sí asignamos la referencia
  FormInterfazCorreosProgramados.Show;
  Self.Hide;
end;

procedure TFormInterfazUsuario.btnAgregarContactoClick(Sender: TObject);
begin
  if not Assigned(FormInterfazAgregarContacto) then
    FormInterfazAgregarContacto := TFormInterfazAgregarContacto.Create(Application);

  FormInterfazAgregarContacto.SetUsuarioID(FUsuarioID);
  FormInterfazAgregarContacto.SetUsuarioForm(Self);
  FormInterfazAgregarContacto.Show;
  Self.Hide;
end;

// -------------------- NUEVO: Botón Generar Reportes --------------------
procedure TFormInterfazUsuario.btnGenerarReportesClick(Sender: TObject);
var
  carpeta: string;
begin
  try
    if Trim(FNombreUsuario) = '' then
    begin
      ShowMessage('Nombre de usuario no definido. No se pueden generar reportes.');
      Exit;
    end;

    // Llamamos a las funciones de reportes pasándoles el nombre del usuario y su ID.
    GenerarReporteCorreos(FNombreUsuario, FUsuarioID);
    GenerarReportePapelera(FNombreUsuario, FUsuarioID);
    GenerarReporteCorreosProgramados(FNombreUsuario, FUsuarioID);
    GenerarReporteContactos(FNombreUsuario, FUsuarioID);

    carpeta := ExtractFilePath(ParamStr(0)) + Format('%s - Reportes', [FNombreUsuario]);
    ShowMessage('Reportes generados correctamente en: ' + carpeta);
  except
    on E: Exception do
      ShowMessage('Error al generar reportes: ' + E.Message);
  end;
end;

end.

