unit InterfazActualizarPerfil;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, usuarios, estructuras;

type

  { TFormInterfazActualizarPerfil }

  TFormInterfazActualizarPerfil = class(TForm)
    btnActualizar: TButton;
    btnVolver: TButton;
    EditNombre: TEdit;
    EditUsuario: TEdit;
    EditCorreo: TEdit;
    EditTelefono: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    procedure btnActualizarClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FUsuarioID: Integer;
    FUsuarioReal: PUsuario; // Puntero al usuario real
    procedure CargarDatosUsuario;
  public
    procedure SetUsuario(id: Integer; usuarioReal: PUsuario);
  end;

var
  FormInterfazActualizarPerfil: TFormInterfazActualizarPerfil;

implementation

{$R *.lfm}

uses
  InterfazUsuario; // para poder mostrar FormInterfazUsuario al volver

{ ------------------- PUBLIC ------------------- }

procedure TFormInterfazActualizarPerfil.SetUsuario(id: Integer; usuarioReal: PUsuario);
begin
  FUsuarioID := id;
  FUsuarioReal := usuarioReal;
  CargarDatosUsuario;
end;

{ ------------------- PRIVATE ------------------- }

procedure TFormInterfazActualizarPerfil.CargarDatosUsuario;
begin
  if FUsuarioReal <> nil then
  begin
    EditNombre.Text := FUsuarioReal^.nombre;
    EditNombre.Enabled := False; // Solo lectura

    EditCorreo.Text := FUsuarioReal^.email;
    EditCorreo.Enabled := False; // Solo lectura

    EditUsuario.Text := FUsuarioReal^.usuario;
    EditUsuario.Enabled := True;

    EditTelefono.Text := IntToStr(FUsuarioReal^.telefono);
    EditTelefono.Enabled := True;
  end;
end;

procedure TFormInterfazActualizarPerfil.btnActualizarClick(Sender: TObject);
var
  nuevoUsuario: string;
  nuevoTelefono: Integer;
begin
  if FUsuarioReal = nil then Exit;

  nuevoUsuario := Trim(EditUsuario.Text);
  nuevoTelefono := StrToIntDef(EditTelefono.Text, FUsuarioReal^.telefono);

  if ModificarUsuario(ListaUsuariosGlobal, FUsuarioID, nuevoUsuario, nuevoTelefono) then
  begin
    ShowMessage('Perfil actualizado correctamente.');
    CargarDatosUsuario; // Refrescar los datos en pantalla
  end
  else
    ShowMessage('Error al actualizar el perfil.');
end;

procedure TFormInterfazActualizarPerfil.btnVolverClick(Sender: TObject);
begin
  if Assigned(FormInterfazUsuario) then
    FormInterfazUsuario.Show;
  Self.Hide;
end;

end.

