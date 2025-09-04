unit InterfazComunidades;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  CargadorJSONComunidades, GlobalComunidades, ListaComunidades, ListaUsuariosComunidad;

type

  { TFormComunidades }

  TFormComunidades = class(TForm)
    btnCrearComunidad: TButton;
    btnVolver: TButton;
    btnAgregar: TButton;
    btnCargaMasiva: TButton;
    comboboxComunidad: TComboBox;
    edtCorreo: TEdit;
    edtNombreComunidad: TEdit;
    lblCorreo: TLabel;
    lblComunidad: TLabel;
    lblNombreComunidad: TLabel;
    OpenDialog1: TOpenDialog;
    procedure btnAgregarClick(Sender: TObject);
    procedure btnCargaMasivaClick(Sender: TObject);
    procedure btnCrearComunidadClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
    procedure comboboxComunidadChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormDestroy(Sender: TObject);
  private
    procedure ActualizarComboBoxComunidades;
    procedure LimpiarCampos;
  public

  end;

var
  FormComunidades: TFormComunidades;

implementation

{$R *.lfm}

uses
  InterfazRoot; // solo en implementation para evitar referencia circular en interface

{ TFormComunidades }

procedure TFormComunidades.FormCreate(Sender: TObject);
begin
  // Inicializar formulario
  LimpiarCampos;
  ActualizarComboBoxComunidades;
end;

procedure TFormComunidades.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // Ocultar en lugar de destruir para que se pueda volver a mostrar desde root
  CloseAction := caHide;
end;

procedure TFormComunidades.FormDestroy(Sender: TObject);
begin
  // No liberar GlobalComunidades aquí; se manejan en la unidad global o en la forma root
  inherited;
end;

procedure TFormComunidades.btnCargaMasivaClick(Sender: TObject);
begin
  // Cargar usuarios desde un JSON seleccionado por el usuario
  if OpenDialog1.Execute then
  begin
    if CargarUsuariosDesdeJSON(OpenDialog1.FileName) then
    begin
      ActualizarComboBoxComunidades; // por si dependiera de usuarios cargados
    end;
  end;
end;

procedure TFormComunidades.btnAgregarClick(Sender: TObject);
var
  Email: String;
  NombreComunidad: String;
begin
  Email := Trim(edtCorreo.Text);

  if Email = '' then
  begin
    ShowMessage('Por favor ingrese un email.');
    edtCorreo.SetFocus;
    Exit;
  end;

  if comboboxComunidad.ItemIndex = -1 then
  begin
    ShowMessage('Por favor seleccione una comunidad.');
    comboboxComunidad.SetFocus;
    Exit;
  end;

  NombreComunidad := comboboxComunidad.Text;

  // Validaciones con las listas globales
  if not GlobalListaComunidades.ExisteComunidad(NombreComunidad) then
  begin
    ShowMessage('La comunidad seleccionada no existe.');
    ActualizarComboBoxComunidades;
    Exit;
  end;

  if not GlobalListaUsuariosComunidad.ExisteUsuario(Email) then
  begin
    ShowMessage('El usuario con email "' + Email + '" no se encuentra en la lista de usuarios cargados.' +
                #13#10 + 'Primero debe realizar la carga masiva de usuarios.');
    edtCorreo.SelectAll;
    edtCorreo.SetFocus;
    Exit;
  end;

  if GlobalListaComunidades.AgregarUsuarioAComunidad(NombreComunidad, Email, GlobalListaUsuariosComunidad) then
  begin
    ShowMessage('Usuario agregado exitosamente a la comunidad "' + NombreComunidad + '".' +
                #13#10 + 'Email: ' + Email +
                #13#10 + 'Total miembros: ' + IntToStr(GlobalListaComunidades.ObtenerCantidadMiembros(NombreComunidad)));
    edtCorreo.Clear;
    edtCorreo.SetFocus;
  end
  else
  begin
    ShowMessage('No se pudo agregar el usuario. Posibles causas:' +
                #13#10 + '- El usuario ya pertenece a esta comunidad' +
                #13#10 + '- Error interno del sistema');
  end;
end;

procedure TFormComunidades.btnCrearComunidadClick(Sender: TObject);
var
  NombreComunidad: String;
begin
  NombreComunidad := Trim(edtNombreComunidad.Text);

  if NombreComunidad = '' then
  begin
    ShowMessage('Por favor ingrese un nombre para la comunidad.');
    edtNombreComunidad.SetFocus;
    Exit;
  end;

  if GlobalListaComunidades.ExisteComunidad(NombreComunidad) then
  begin
    ShowMessage('Ya existe una comunidad con el nombre: ' + NombreComunidad);
    edtNombreComunidad.SelectAll;
    edtNombreComunidad.SetFocus;
    Exit;
  end;

  GlobalListaComunidades.CrearComunidad(NombreComunidad);
  ShowMessage('Comunidad "' + NombreComunidad + '" creada exitosamente.');

  ActualizarComboBoxComunidades;
  LimpiarCampos;
  comboboxComunidad.ItemIndex := comboboxComunidad.Items.IndexOf(NombreComunidad);
end;

procedure TFormComunidades.btnVolverClick(Sender: TObject);
begin
  // Mostrar la interfaz root y ocultar esta ventana
  if Assigned(FormInterfazRoot) then
  begin
    FormInterfazRoot.Show;
    Self.Hide;
  end;
end;

procedure TFormComunidades.comboboxComunidadChange(Sender: TObject);
begin

end;

procedure TFormComunidades.ActualizarComboBoxComunidades;
var
  ComunidadActual: PComunidad;
  IndiceAnterior: Integer;
begin
  IndiceAnterior := comboboxComunidad.ItemIndex;
  comboboxComunidad.Clear;

  ComunidadActual := GlobalListaComunidades.Primera;
  while ComunidadActual <> nil do
  begin
    comboboxComunidad.Items.Add(ComunidadActual^.Nombre);
    ComunidadActual := ComunidadActual^.Siguiente;
  end;

  if (IndiceAnterior >= 0) and (IndiceAnterior < comboboxComunidad.Items.Count) then
    comboboxComunidad.ItemIndex := IndiceAnterior;
end;

procedure TFormComunidades.LimpiarCampos;
begin
  edtNombreComunidad.Clear;
  edtCorreo.Clear;
  comboboxComunidad.ItemIndex := -1;
end;

end.

