unit InterfazRoot;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  usuarios, estructuras, reportesroot; // mantiene tus dependencias originales

type
  { TFormInterfazRoot }
  TFormInterfazRoot = class(TForm)
    btnCargaMasiva: TButton;
    btnReportedeComunidades: TButton;
    btnReportedeUsuario: TButton;
    btnReportedeRelaciones: TButton;
    btnVolver: TButton;
    btnComunidades: TButton;
    Label1: TLabel;
    procedure btnComunidadesClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
    procedure btnCargaMasivaClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure btnReportedeUsuarioClick(Sender: TObject);
    procedure btnReportedeRelacionesClick(Sender: TObject);
    procedure btnReportedeComunidadesClick(Sender: TObject);
  private
    FLoginForm: TForm;
    function GetTotalUsuariosGlobal: Integer;
  public
    procedure SetLoginForm(aForm: TForm);
  end;

var
  FormInterfazRoot: TFormInterfazRoot;

implementation

{$R *.lfm}

uses
  InterfazComunidades,    // solo en implementation para evitar circularidad en interface
  GlobalComunidades,      // manejo de inicialización de listas globales
  reportescomunidades;    // la unidad que genera .dot y .png

{ TFormInterfazRoot }

procedure TFormInterfazRoot.FormCreate(Sender: TObject);
begin
  // Asignar handlers si no se hicieron desde el diseñador o para mayor seguridad
  btnVolver.OnClick := @btnVolverClick;
  btnCargaMasiva.OnClick := @btnCargaMasivaClick;
  btnReportedeUsuario.OnClick := @btnReportedeUsuarioClick;
  btnReportedeRelaciones.OnClick := @btnReportedeRelacionesClick;
  btnComunidades.OnClick := @btnComunidadesClick;
  btnReportedeComunidades.OnClick := @btnReportedeComunidadesClick;

  // Inicializar sistemas globales de comunidades (si no se hizo antes)
  try
    InicializarSistemaComunidades;
  except
    // No queremos que la interfaz se cierre por un error en inicialización
    on E: Exception do
      ShowMessage('Error inicializando sistema de comunidades: ' + E.Message);
  end;
end;

procedure TFormInterfazRoot.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // Aquí no liberamos inmediatamente las estructuras globales si la app sigue viva.
  // Si esta forma es la principal y la app se cierra, podemos finalizar sistema:
  try
    FinalizarSistemaComunidades;
  except
    // ignorar errores en finalización
  end;
end;

procedure TFormInterfazRoot.SetLoginForm(aForm: TForm);
begin
  FLoginForm := aForm;
end;

procedure TFormInterfazRoot.btnVolverClick(Sender: TObject);
begin
  if Assigned(FLoginForm) then
  begin
    FLoginForm.Show;
    Self.Hide;
  end;
end;

procedure TFormInterfazRoot.btnComunidadesClick(Sender: TObject);
begin
  // Mostrar el formulario de comunidades y ocultar root
  if not Assigned(FormComunidades) then
    Application.CreateForm(TFormComunidades, FormComunidades);

  FormComunidades.Show;
  Self.Hide;
end;

procedure TFormInterfazRoot.btnCargaMasivaClick(Sender: TObject);
var
  ruta: string;
  total: Integer;
begin
  ruta := '/home/edd/Desktop/[EDD]2S2025_202300689_2/data/usuarios.json';
  try
    // Llamada a tu función existente para cargar usuarios globales
    CargarJSON(ListaUsuariosGlobal, ruta);
    total := GetTotalUsuariosGlobal;
    ShowMessage(Format('Usuarios cargados correctamente. Total: %d', [total]));
  except
    on E: Exception do
      ShowMessage('Error al cargar usuarios: ' + E.Message);
  end;
end;

function TFormInterfazRoot.GetTotalUsuariosGlobal: Integer;
var
  actual: PUsuarioNodo;
begin
  Result := 0;
  actual := ListaUsuariosGlobal.primero;
  while actual <> nil do
  begin
    Inc(Result);
    actual := actual^.siguiente;
  end;
end;

// -------------------- Reportes --------------------
procedure TFormInterfazRoot.btnReportedeUsuarioClick(Sender: TObject);
begin
  try
    GenerarReporteUsuarios();
    ShowMessage('Reporte de usuarios generado correctamente en Root-Reportes');
  except
    on E: Exception do
      ShowMessage('Error al generar reporte de usuarios: ' + E.Message);
  end;
end;

procedure TFormInterfazRoot.btnReportedeRelacionesClick(Sender: TObject);
begin
  try
    GenerarReporteRelaciones();
    ShowMessage('Reporte de relaciones generado correctamente en Root-Reportes');
  except
    on E: Exception do
      ShowMessage('Error al generar reporte de relaciones: ' + E.Message);
  end;
end;

procedure TFormInterfazRoot.btnReportedeComunidadesClick(Sender: TObject);
begin
  try
    // Llama a la función que crea la carpeta y genera .dot + .png
    GenerarReporteComunidades();
    // La función muestra su propio mensaje al terminar, pero dejamos otro de confirmación si queremos
    // ShowMessage('Reporte de comunidades generado correctamente.');
  except
    on E: Exception do
      ShowMessage('Error al generar reporte de comunidades: ' + E.Message);
  end;
end;

end.

