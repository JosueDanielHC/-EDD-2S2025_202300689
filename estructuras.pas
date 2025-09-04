unit estructuras;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DateUtils;

type
  //-------------Adelanto de punteros (para referencias cruzadas)-----------
  PUsuario = ^TUsuario;
  PUsuarioNodo = ^TUsuarioNodo;
  PListaUsuarios = ^TListaUsuarios;
  PContacto = ^TContacto;
  PListaContactos = ^TListaContactos;

  PCorreo = ^TCorreo;
  PNodoCorreo = ^TNodoCorreo;
  PListaCorreos = ^TListaCorreos;

  PPapelera = ^TPapelera;
  PNodoPapelera = ^TNodoPapelera;
  PListaPapelera = ^TListaPapelera;

  PCorreoProgramado = ^TCorreoProgramado;
  PNodoCorreoProgramado = ^TNodoCorreoProgramado;
  PListaCorreoProgramado = ^TListaCorreoProgramado;

  //================ USUARIO (lista simple) =================
  TUsuario = record
    id: Integer;
    nombre: string;
    usuario: string;
    password: string;
    email: string;
    telefono: Integer;
    listaContactos: PListaContactos; // cada usuario tiene su propia lista de contactos
    listaPapelera: PListaPapelera;   // cada usuario tiene su propia pila de papelera
  end;

  TUsuarioNodo = record
    datos: PUsuario;
    siguiente: PUsuarioNodo; // lista simple
  end;

  TListaUsuarios = record
    primero: PUsuarioNodo;
  end;

  //================ CONTACTO (lista circular doble) =================
  TContacto = record
    usuarioRef: PUsuario; // apunta al usuario correspondiente
    siguiente: PContacto;
    anterior: PContacto;
  end;

  TListaContactos = record
    primero: PContacto;
  end;

  //================ CORREO (lista doblemente enlazada) =================
  TCorreo = record
    id: Integer;
    remitente: PContacto;        // compatibilidad con código antiguo
    remitenteUsuario: PUsuario;  // nuevo: referencia directa al usuario remitente
    destinatarioUsuario: PUsuario; // nuevo: referencia directa al usuario destinatario
    estado: string;         // "NL" o "L"
    programado: string;     // "Si" o "No"
    asunto: string;
    fecha: TDateTime;       // fecha de la computadora
    hora: TTime;            // inicializa vacía
    mensaje: string;
  end;

  TNodoCorreo = record
    datos: PCorreo;
    siguiente: PNodoCorreo;
    anterior: PNodoCorreo;
  end;

  TListaCorreos = record
    primero: PNodoCorreo;
    ultimo: PNodoCorreo;
  end;

  //================ PAPELERA (pila) =================
  TPapelera = record
    id: Integer;            // inicia en 100, autoincremental
    remitente: string;      // copia del email remitente
    estado: string;         // "Eliminado"
    programado: string;
    asunto: string;
    fecha: TDateTime;
    hora: TTime;
    mensaje: string;
  end;

  TNodoPapelera = record
    datos: PPapelera;
    siguiente: PNodoPapelera;
  end;

  TListaPapelera = record
    tope: PNodoPapelera;
    contadorID: Integer;    // inicia en 100, sube con cada apilado
  end;

  //================ CORREO PROGRAMADO (cola) =================
  TCorreoProgramado = record
    id: Integer;            // inicia en 200
    remitenteID: Integer;   // ID del usuario remitente
    remitente: string;      // correo del remitente (email)
    estado: string;         // "Programado"
    programado: string;     // "Si"
    asunto: string;
    fecha: TDateTime;
    hora: TTime;
    mensaje: string;
  end;

  TNodoCorreoProgramado = record
    datos: PCorreoProgramado;
    siguiente: PNodoCorreoProgramado;
  end;

  TListaCorreoProgramado = record
    primero: PNodoCorreoProgramado;
    ultimo: PNodoCorreoProgramado;
    contadorID: Integer;    // inicia en 200
  end;

var
  ListaUsuariosGlobal: TListaUsuarios;
  ListaCorreosGlobal: TListaCorreos;
  ListaPapeleraGlobal: TListaPapelera; // fallback/global
  ListaCorreosProgramadosGlobal: TListaCorreoProgramado;

implementation

initialization
  ListaUsuariosGlobal.primero := nil;
  ListaCorreosGlobal.primero := nil;
  ListaCorreosGlobal.ultimo := nil;
  ListaPapeleraGlobal.tope := nil;
  ListaPapeleraGlobal.contadorID := 100;
  ListaCorreosProgramadosGlobal.primero := nil;
  ListaCorreosProgramadosGlobal.ultimo := nil;
  ListaCorreosProgramadosGlobal.contadorID := 200;

end.

