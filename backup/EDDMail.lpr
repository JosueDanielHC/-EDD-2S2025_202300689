program EDDMail;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX} cthreads, {$ENDIF}
  {$IFDEF HASAMIGA} athreads, {$ENDIF}
  Interfaces, Forms, datetimectrls,
  InterfazLogin, InterfazRoot, InterfazUsuario,  // <- agrega InterfazUsuario aquí
  usuarios, estructuras, contactos, correos, papeleras, correosprogramados,
  InterfazVerCorreo, InterfazEnviarCorreo, InterfazPapelera,
  InterfazBuscarenPapelera, InterfazProgramarCorreo, InterfazCorreosProgramados,
  InterfazAgregarContacto, InterfazContactos, InterfazActualizarPerfil,
  InterfazAgregarUsuario, reportesusuario, reportesroot, InterfazComunidades,
  ListaUsuariosComunidad, ListaComunidades, GlobalComunidades,
CargadorJSONComunidades, reportescomunidades;

{$R *.res}

begin
  Application.Initialize;
  Application.Scaled := True;
  Application.MainFormOnTaskBar := True;

  // Crear forms
  Application.CreateForm(TFormInterfazLogin, FormInterfazLogin);
  Application.CreateForm(TFormInterfazRoot, FormInterfazRoot);
  Application.CreateForm(TFormInterfazUsuario, FormInterfazUsuario);

  // Pasar referencias
  FormInterfazLogin.SetRootForm(FormInterfazRoot);
  FormInterfazRoot.SetLoginForm(FormInterfazLogin);
  FormInterfazUsuario.SetLoginForm(FormInterfazLogin); // para volver al login
  Application.CreateForm(TFormVerCorreo, FormVerCorreo);
  Application.CreateForm(TFormInterfazEnviarCorreo, FormInterfazEnviarCorreo);
  Application.CreateForm(TFormInterfazPapelera, FormInterfazPapelera);
  Application.CreateForm(TFormInterfazBuscarenPapelera,
    FormInterfazBuscarenPapelera);
  Application.CreateForm(TFormInterfazProgramarCorreo,
    FormInterfazProgramarCorreo);
  Application.CreateForm(TFormInterfazCorreosProgramados,
    FormInterfazCorreosProgramados);
  Application.CreateForm(TFormInterfazAgregarContacto,
    FormInterfazAgregarContacto);
  Application.CreateForm(TFormInterfazContactos, FormInterfazContactos);
  Application.CreateForm(TFormInterfazActualizarPerfil,
    FormInterfazActualizarPerfil);
  Application.CreateForm(TFormInterfazAgregarUsuario, FormInterfazAgregarUsuario
    );
  Application.CreateForm(TFormComunidades, FormComunidades);
  Application.Run;
end.

