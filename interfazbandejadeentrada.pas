unit InterfazBandejadeEntrada;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, Dialogs, Types, Graphics,
  estructuras, correos, interfazvercorreo;

type
  { TFormInterfazBandejadeEntrada }
  TFormInterfazBandejadeEntrada = class(TForm)
    btnAZ: TButton;
    btnVolver: TButton;
    btnContador: TButton;
    btnBandejadeEntrada: TButton;
    ListBox1: TListBox;
    procedure FormCreate(Sender: TObject);
    procedure btnBandejadeEntradaClick(Sender: TObject);
    procedure btnAZClick(Sender: TObject);
    procedure btnContadorClick(Sender: TObject);
    procedure ListBox1DblClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FUsuarioID: Integer;
    ListaFiltrada: array of PNodoCorreo;
    procedure CargarCorreosEnListBox;
    function BuscarUsuarioDuenioContacto(cont: PContacto; var usuarios: TListaUsuarios): PUsuarioNodo;
    procedure EnsureListBoxExists;
    procedure ListBox1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  public
    procedure CargarCorreosEnTablaPublic;
    procedure SetUsuarioID(id: Integer);
  end;

var
  FormInterfazBandejadeEntrada: TFormInterfazBandejadeEntrada;

implementation

{$R *.lfm}

uses
  InterfazUsuario;

{ ==================== UTILIDADES ==================== }

procedure TFormInterfazBandejadeEntrada.EnsureListBoxExists;
begin
  if not Assigned(ListBox1) then
  begin
    ListBox1 := TListBox.Create(Self);
    ListBox1.Parent := Self;
    ListBox1.Left := 8;
    ListBox1.Top := 56;
    ListBox1.Width := Self.ClientWidth - 16;
    ListBox1.Height := Self.ClientHeight - ListBox1.Top - 8;
    ListBox1.AnchorSide[akLeft].Side := asrLeft;
    ListBox1.AnchorSide[akTop].Side := asrTop;
    ListBox1.AnchorSide[akRight].Side := asrRight;
    ListBox1.AnchorSide[akBottom].Side := asrBottom;
    ListBox1.OnDblClick := @ListBox1DblClick;
    ListBox1.OnMouseDown := @ListBox1MouseDown;
  end
  else
  begin
    // si existe en .lfm, asegurar que los handlers estén conectados
    ListBox1.OnDblClick := @ListBox1DblClick;
    ListBox1.OnMouseDown := @ListBox1MouseDown;
  end;
end;

function TFormInterfazBandejadeEntrada.BuscarUsuarioDuenioContacto(cont: PContacto; var usuarios: TListaUsuarios): PUsuarioNodo;
var
  u: PUsuarioNodo;
  c, primero: PContacto;
begin
  Result := nil;
  if cont = nil then Exit;

  u := usuarios.primero;
  while u <> nil do
  begin
    if (u^.datos <> nil) and (u^.datos^.listaContactos <> nil) then
    begin
      c := u^.datos^.listaContactos^.primero;
      if c <> nil then
      begin
        primero := c;
        repeat
          if c = cont then
          begin
            Result := u;
            Exit;
          end;
          c := c^.siguiente;
        until c = primero;
      end;
    end;
    u := u^.siguiente;
  end;
end;

{ ==================== EVENTOS / LÓGICA ==================== }

procedure TFormInterfazBandejadeEntrada.FormCreate(Sender: TObject);
begin
  FUsuarioID := -1;
  EnsureListBoxExists;
end;

procedure TFormInterfazBandejadeEntrada.SetUsuarioID(id: Integer);
begin
  FUsuarioID := id;
end;

procedure TFormInterfazBandejadeEntrada.CargarCorreosEnTablaPublic;
begin
  CargarCorreosEnListBox;
end;

procedure TFormInterfazBandejadeEntrada.btnBandejadeEntradaClick(Sender: TObject);
begin
  CargarCorreosEnListBox;
end;

procedure TFormInterfazBandejadeEntrada.btnAZClick(Sender: TObject);
begin
  OrdenarCorreosPorAsunto(ListaCorreosGlobal);
  CargarCorreosEnListBox;
end;

procedure TFormInterfazBandejadeEntrada.btnContadorClick(Sender: TObject);
var
  i, totalNL: Integer;
begin
  totalNL := 0;
  if Length(ListaFiltrada) > 0 then
  begin
    for i := 0 to High(ListaFiltrada) do
      if (ListaFiltrada[i] <> nil) and (ListaFiltrada[i]^.datos^.estado = 'NL') then
        Inc(totalNL);
  end;
  btnContador.Caption := 'No leídos: ' + IntToStr(totalNL);
end;

procedure TFormInterfazBandejadeEntrada.CargarCorreosEnListBox;
var
  actual: PNodoCorreo;
  count: Integer;
  texto: string;
  remitenteOwner: PUsuarioNodo;
  recipientID: Integer;
const
  SUFIJO_VER = ' - Ver';
begin
  EnsureListBoxExists;

  ListBox1.Items.BeginUpdate;
  try
    ListBox1.Clear;

    // contar correos cuyo destinatario (usuarioRef del contacto guardado en el correo) sea FUsuarioID
    count := 0;
    actual := ListaCorreosGlobal.primero;
    while actual <> nil do
    begin
      recipientID := -1;
      if Assigned(actual^.datos) and Assigned(actual^.datos^.remitente) and Assigned(actual^.datos^.remitente^.usuarioRef) then
        recipientID := actual^.datos^.remitente^.usuarioRef^.id;

      if recipientID = FUsuarioID then
        Inc(count);

      actual := actual^.siguiente;
    end;

    if count > 0 then
      SetLength(ListaFiltrada, count)
    else
      SetLength(ListaFiltrada, 0);

    // llenar lista y listbox
    count := 0;
    actual := ListaCorreosGlobal.primero;
    while actual <> nil do
    begin
      recipientID := -1;
      if Assigned(actual^.datos) and Assigned(actual^.datos^.remitente) and Assigned(actual^.datos^.remitente^.usuarioRef) then
        recipientID := actual^.datos^.remitente^.usuarioRef^.id;

      if recipientID = FUsuarioID then
      begin
        ListaFiltrada[count] := actual;

        // buscar dueño del contacto (es quien envió)
        remitenteOwner := BuscarUsuarioDuenioContacto(actual^.datos^.remitente, ListaUsuariosGlobal);
        if remitenteOwner <> nil then
          texto := Format('[%s] %s - De: %s%s', [actual^.datos^.estado,
                                                actual^.datos^.asunto,
                                                remitenteOwner^.datos^.email,
                                                SUFIJO_VER])
        else
          texto := Format('[%s] %s - De: <desconocido>%s', [actual^.datos^.estado,
                                                           actual^.datos^.asunto,
                                                           SUFIJO_VER]);

        ListBox1.Items.Add(texto);
        Inc(count);
      end;

      actual := actual^.siguiente;
    end;
  finally
    ListBox1.Items.EndUpdate;
  end;

  btnContadorClick(nil);
end;

procedure TFormInterfazBandejadeEntrada.ListBox1DblClick(Sender: TObject);
var
  indice: Integer;
  correo: PNodoCorreo;
begin
  EnsureListBoxExists;
  indice := ListBox1.ItemIndex;
  if (indice < 0) or (indice > High(ListaFiltrada)) then Exit;

  correo := ListaFiltrada[indice];
  if Assigned(correo) and Assigned(correo^.datos) then
  begin
    if not Assigned(FormVerCorreo) then
      Application.CreateForm(TFormVerCorreo, FormVerCorreo);

    FormVerCorreo.MostrarCorreo(correo^.datos);
    FormVerCorreo.Show;
    Self.Hide;

    // marcar leído y refrescar
    correo^.datos^.estado := 'L';
    CargarCorreosEnListBox;
  end;
end;

procedure TFormInterfazBandejadeEntrada.ListBox1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  idx: Integer;
  itemText, beforeVer: string;
  posVer, textLeft, textWidthBefore, verStart: Integer;
  correo: PNodoCorreo;
  SUFIJO_VER: string;
begin
  EnsureListBoxExists;
  // obtener índice del item clickeado
  idx := ListBox1.ItemAtPos(Point(X, Y), True);
  if idx = -1 then Exit;

  // seleccionar visualmente
  ListBox1.ItemIndex := idx;

  itemText := ListBox1.Items[idx];
  SUFIJO_VER := ' - Ver';

  // buscar sufijo usando Pos y verificar que esté al final
  posVer := Pos(SUFIJO_VER, itemText);
  if (posVer = 0) or (posVer + Length(SUFIJO_VER) - 1 <> Length(itemText)) then
    Exit; // no tiene " - Ver" al final

  beforeVer := Copy(itemText, 1, posVer - 1);

  // margen izquierdo aproximado (LCL típicamente usa un margen pequeño)
  textLeft := 2;
  // ancho del texto anterior al " - Ver"
  textWidthBefore := ListBox1.Canvas.TextWidth(beforeVer);
  verStart := textLeft + textWidthBefore;

  // si el X del click está dentro de la región del "Ver" (o a la derecha del inicio), abrimos
  if X >= verStart then
  begin
    // abrir el correo correspondiente
    if (idx >= 0) and (idx <= High(ListaFiltrada)) then
    begin
      correo := ListaFiltrada[idx];
      if Assigned(correo) and Assigned(correo^.datos) then
      begin
        if not Assigned(FormVerCorreo) then
          Application.CreateForm(TFormVerCorreo, FormVerCorreo);

        FormVerCorreo.MostrarCorreo(correo^.datos);
        FormVerCorreo.Show;
        Self.Hide;

        correo^.datos^.estado := 'L';
        CargarCorreosEnListBox;
      end;
    end;
  end;
end;

procedure TFormInterfazBandejadeEntrada.btnVolverClick(Sender: TObject);
begin
  if Assigned(FormInterfazUsuario) then
    FormInterfazUsuario.Show;
  Self.Hide;
end;

end.

