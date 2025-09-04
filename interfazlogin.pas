unit InterfazLogin;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  estructuras;

type
  { TFormInterfazLogin }
  TFormInterfazLogin = class(TForm)
    btnIniciarSesion: TButton;
    btnCrearCuenta: TButton;
    EditEmail: TEdit;
    EditPassword: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    procedure btnCrearCuentaClick(Sender: TObject);
    procedure btnIniciarSesionClick(Sender: TObject);
  private
    FRootForm: TForm;
  public
    procedure SetRootForm(aForm: TForm);
  end;

var
  FormInterfazLogin: TFormInterfazLogin;

implementation

{$R *.lfm}

uses
  InterfazUsuario,            // <- agregado aquí para que FormInterfazUsuario sea visible
  InterfazActualizarPerfil,
  InterfazAgregarUsuario;     // importadas en implementación para evitar referencias circulares

procedure TFormInterfazLogin.SetRootForm(aForm: TForm);
begin
  FRootForm := aForm;
end;

procedure TFormInterfazLogin.btnIniciarSesionClick(Sender: TObject);
var
  actual: PUsuarioNodo;
  encontrado: Boolean;
begin
  // Caso root
  if (EditEmail.Text = 'root@edd.com') and (EditPassword.Text = 'root123') then
  begin
    ShowMessage('Bienvenido root');
    if Assigned(FRootForm) then
    begin
      FRootForm.Show;
      Self.Hide;
    end;
    Exit;
  end;

  // Buscar usuario en la lista global
  encontrado := False;
  actual := ListaUsuariosGlobal.primero;
  while actual <> nil do
  begin
    if (actual^.datos^.email = EditEmail.Text) and
       (actual^.datos^.password = EditPassword.Text) then
    begin
      encontrado := True;
      Break;
    end;
    actual := actual^.siguiente;
  end;

  if encontrado then
  begin
    // Configurar InterfazUsuario con NOMBRE e ID reales
    FormInterfazUsuario.SetLoginForm(Self);
    FormInterfazUsuario.SetUsuarioLogueado(actual^.datos^.nombre, actual^.datos^.id);
    FormInterfazUsuario.Show;
    Self.Hide;
  end
  else
  begin
    ShowMessage('Credenciales incorrectas');
    EditPassword.Text := '';
  end;
end;

procedure TFormInterfazLogin.btnCrearCuentaClick(Sender: TObject);
begin
  // Abrir formulario de crear cuenta (InterfazAgregarUsuario)
  if not Assigned(FormInterfazAgregarUsuario) then
    FormInterfazAgregarUsuario := TFormInterfazAgregarUsuario.Create(Application);

  // Pasar referencia al login para que el formulario nuevo pueda volver al login
  FormInterfazAgregarUsuario.SetLoginForm(Self);

  FormInterfazAgregarUsuario.Show;
  Self.Hide;
end;

end.


