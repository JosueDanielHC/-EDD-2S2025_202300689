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
  // Asegurarse que las estructuras globales estén inicializadas
  try
    InicializarSistemaComunidades;
  except
    on E: Exception do
      ShowMessage('Error inicializando sistema de comunidades: ' + E.Message);
  end;

  // Si OpenDialog1 no fue creado en el .lfm, lo dejamos en nil y lo crearemos solo cuando se necesite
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
  // No liberar las variables globales aquí; se manejan en la unidad global o en la forma root
  inherited;
end;

procedure TFormComunidades.btnCargaMasivaClick(Sender: TObject);
var
  dlg: TOpenDialog;
  ownDlg: Boolean;
begin
  // Usar OpenDialog1 si existe, si no crear uno temporal y liberarlo al final
  dlg := OpenDialog1;
  ownDlg := False;
  if not Assigned(dlg) then
  begin
    dlg := TOpenDialog.Create(Self);
    ownDlg := True;
  end;

  try
    // Intentar ejecutar el diálogo con protección contra excepciones
    try
      if dlg.Execute then
      begin
        try
          if CargarUsuariosDesdeJSON(dlg.FileName) then
          begin
            // Actualizar combobox en caso de que las comunidades dependan de la carga
            ActualizarComboBoxComunidades;
          end;
        except
          on E: Exception do
            ShowMessage('Error durante la carga masiva: ' + E.Message);
        end;
      end;
    except
      on E: Exception do
        ShowMessage('Error al abrir el diálogo de selección de archivo: ' + E.Message);
    end;
  finally
    if ownDlg then
      dlg.Free;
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

  // Validaciones con las listas globales (protegidas con Assigned)
  if not Assigned(GlobalListaComunidades) then
  begin
    ShowMessage('Sistema de comunidades no inicializado.');
    Exit;
  end;

  if not Assigned(GlobalListaUsuariosComunidad) then
  begin
    ShowMessage('Sistema de usuarios de comunidad no inicializado.');
    Exit;
  end;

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

  if not Assigned(GlobalListaComunidades) then
  begin
    ShowMessage('Sistema de comunidades no inicializado.');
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
  // Si se necesita reaccionar al cambio, implementar aquí.
end;

procedure TFormComunidades.ActualizarComboBoxComunidades;
var
  ComunidadActual: PComunidad;
  IndiceAnterior: Integer;
begin
  IndiceAnterior := comboboxComunidad.ItemIndex;
  comboboxComunidad.Clear;

  if not Assigned(GlobalListaComunidades) then Exit;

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

