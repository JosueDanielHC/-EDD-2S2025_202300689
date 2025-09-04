unit InterfazVerCorreo;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  correos, papeleras, estructuras;

type

  { TFormVerCorreo }

  TFormVerCorreo = class(TForm)
    Label1: TLabel;
    LabelRemitente: TLabel;
    LabelAsunto: TLabel;
    LabelFecha: TLabel;
    MemoMensaje: TMemo;
    BtnEliminar: TButton;
    BtnCerrar: TButton;
    procedure BtnCerrarClick(Sender: TObject);
    procedure BtnEliminarClick(Sender: TObject);
  private
    FCorreo: PCorreo;
  public
    procedure MostrarCorreo(Correo: PCorreo);
  end;

var
  FormVerCorreo: TFormVerCorreo;

implementation

{$R *.lfm}

uses
  InterfazBandejadeEntrada; // en implementation para evitar circularidad en interfaces

{ TFormVerCorreo }

procedure TFormVerCorreo.MostrarCorreo(Correo: PCorreo);
var
  remitenteUsuario: PUsuario;
begin
  FCorreo := Correo;
  if Assigned(FCorreo) then
  begin
    if (FCorreo^.remitente <> nil) and (FCorreo^.remitente^.usuarioRef <> nil) then
    begin
      remitenteUsuario := FCorreo^.remitente^.usuarioRef;
      LabelRemitente.Caption := 'De: ' + remitenteUsuario^.email;
    end
    else
      LabelRemitente.Caption := 'De: <desconocido>';

    LabelAsunto.Caption := 'Asunto: ' + FCorreo^.asunto;
    LabelFecha.Caption  := 'Fecha: ' + DateTimeToStr(FCorreo^.fecha);
    MemoMensaje.Text    := FCorreo^.mensaje;
  end
  else
  begin
    LabelRemitente.Caption := 'De: <sin correo>';
    LabelAsunto.Caption := 'Asunto:';
    LabelFecha.Caption := 'Fecha:';
    MemoMensaje.Text := '';
  end;
end;

procedure TFormVerCorreo.BtnEliminarClick(Sender: TObject);
begin
  if Assigned(FCorreo) then
  begin
    if (FCorreo^.remitente <> nil) and (FCorreo^.remitente^.usuarioRef <> nil) then
      AgregarCorreoAPapelera(
        ListaPapeleraGlobal,
        FCorreo^.asunto,
        FCorreo^.remitente^.usuarioRef^.email,
        FCorreo^.mensaje,
        FCorreo^.programado,
        FCorreo^.fecha,
        FCorreo^.hora
      )
    else
      AgregarCorreoAPapelera(
        ListaPapeleraGlobal,
        FCorreo^.asunto,
        '<desconocido>',
        FCorreo^.mensaje,
        FCorreo^.programado,
        FCorreo^.fecha,
        FCorreo^.hora
      );

    ShowMessage('El correo ha sido movido a la papelera.');

    // Después de eliminar queremos que el usuario vuelva a la bandeja.
    if not Assigned(FormInterfazBandejadeEntrada) then
      Application.CreateForm(TFormInterfazBandejadeEntrada, FormInterfazBandejadeEntrada);

    // refrescar bandeja antes de cerrar
    FormInterfazBandejadeEntrada.CargarCorreosEnTablaPublic;
    FormInterfazBandejadeEntrada.Show;

    Close;
  end;
end;

procedure TFormVerCorreo.BtnCerrarClick(Sender: TObject);
begin
  // Marcar como leído si estaba en NL
  if Assigned(FCorreo) then
  begin
    if AnsiCompareText(FCorreo^.estado, 'NL') = 0 then
      FCorreo^.estado := 'L';
  end;

  // Asegurar que la bandeja exista y esté actualizada, luego mostrarla
  if not Assigned(FormInterfazBandejadeEntrada) then
    Application.CreateForm(TFormInterfazBandejadeEntrada, FormInterfazBandejadeEntrada);

  FormInterfazBandejadeEntrada.CargarCorreosEnTablaPublic;
  FormInterfazBandejadeEntrada.Show;

  Close;
end;

end.

