unit InterfazAgregarUsuario;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  estructuras, usuarios;

type

  { TFormInterfazAgregarUsuario }

  TFormInterfazAgregarUsuario = class(TForm)
    btnAgregarUsuario: TButton;
    btnVolver: TButton;
    EditNombre: TEdit;
    EditUsuario: TEdit;
    EditPassword: TEdit;
    EditEmail: TEdit;
    EditTelefono: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    procedure btnAgregarUsuarioClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FLoginForm: TForm; // referencia opcional al login para volver
  public
    procedure SetLoginForm(aForm: TForm);
  end;

var
  FormInterfazAgregarUsuario: TFormInterfazAgregarUsuario;

implementation

{$R *.lfm}

{ TFormInterfazAgregarUsuario }

procedure TFormInterfazAgregarUsuario.SetLoginForm(aForm: TForm);
begin
  FLoginForm := aForm;
end;

procedure TFormInterfazAgregarUsuario.btnAgregarUsuarioClick(Sender: TObject);
var
  nombre, usuario, pass, email: string;
  telefono: Integer;
  exito: Boolean;
begin
  nombre := Trim(EditNombre.Text);
  usuario := Trim(EditUsuario.Text);
  pass := Trim(EditPassword.Text);
  email := Trim(EditEmail.Text);
  telefono := StrToIntDef(Trim(EditTelefono.Text), 0);

  // Validaciones simples (no sustituye validaciones más estrictas si las necesitas)
  if (nombre = '') or (usuario = '') or (pass = '') or (email = '') or (telefono = 0) then
  begin
    ShowMessage('Por favor complete todos los campos correctamente. El teléfono debe ser numérico y distinto de 0.');
    Exit;
  end;

  // Llamamos a la función lógica InsertarUsuario que asigna el ID automáticamente
  exito := InsertarUsuario(ListaUsuariosGlobal, nombre, usuario, pass, email, telefono);

  if exito then
  begin
    ShowMessage('Usuario agregado correctamente.');
    // Limpiar campos
    EditNombre.Text := '';
    EditUsuario.Text := '';
    EditPassword.Text := '';
    EditEmail.Text := '';
    EditTelefono.Text := '';

    // Volver a login si se pasó la referencia
    if Assigned(FLoginForm) then
    begin
      FLoginForm.Show;
      Self.Hide;
    end;
  end
  else
  begin
    ShowMessage('No se pudo agregar el usuario. Verifique que el correo y/o usuario no estén en uso y que el email tenga formato válido @edd.com.');
  end;
end;

procedure TFormInterfazAgregarUsuario.btnVolverClick(Sender: TObject);
begin
  if Assigned(FLoginForm) then
  begin
    FLoginForm.Show;
    Self.Hide;
  end
  else
    Self.Hide; // si no hay referencia, simplemente ocultar
end;

end.

