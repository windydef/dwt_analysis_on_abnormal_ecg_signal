unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, VclTee.TeeGDIPlus, VCLTee.TeEngine,
  VCLTee.Series, Vcl.ExtCtrls, VCLTee.TeeProcs, VCLTee.Chart, Vcl.StdCtrls,math,unit3;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Chart1: TChart;
    Series5: TLineSeries;
    Chart2: TChart;
    Chart3: TChart;
    Chart4: TChart;
    Chart5: TChart;
    Series1: TLineSeries;
    Series2: TLineSeries;
    Series3: TLineSeries;
    Series4: TLineSeries;
    Series8: TLineSeries;
    Series9: TLineSeries;
    Chart6: TChart;
    Series10: TLineSeries;
    Series11: TLineSeries;
    Series12: TLineSeries;
    Series13: TLineSeries;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Label1: TLabel;
    Edit1: TEdit;
    Edit2: TEdit;
    Label2: TLabel;
    Series14: TLineSeries;
    Series15: TLineSeries;
    Series16: TLineSeries;
    Series17: TLineSeries;
    Series18: TLineSeries;
    Series19: TLineSeries;
    Series20: TLineSeries;
    Series21: TLineSeries;
    Series22: TLineSeries;
    Series23: TLineSeries;
    Series24: TLineSeries;
    Series25: TLineSeries;
    Chart7: TChart;
    Series26: TLineSeries;
    Series27: TLineSeries;
    Series28: TLineSeries;
    Series29: TLineSeries;
    ScrollBar1: TScrollBar;
    Series30: TLineSeries;
    Series6: TLineSeries;
    Chart8: TChart;
    Series31: TLineSeries;
    ScrollBar2: TScrollBar;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Button6: TButton;
    Series7: TLineSeries;
    Series32: TLineSeries;
    Label6: TLabel;
    Button5: TButton;
    procedure Button1Click(Sender: TObject);
    procedure directdelta;
    procedure koefisienfilter;
    procedure responfrekuensi;
    procedure plotq;
    procedure openfile;
    procedure konvolusi;
    procedure plotresponfrek;
    procedure movingaverage(panjang:integer);
    procedure tresholding;
    function  fungsiand(A,B:extended):extended;
    procedure deteksi;
    procedure plotfinal;
    procedure plot2;
    procedure plotsqr;
    procedure plotMAV;
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure ScrollBar1Change(Sender: TObject);
    procedure ScrollBar2Change(Sender: TObject);
    procedure Button6Click(Sender: TObject);

  private
    { Private declarations }
  public
    { Public declarations }
  end;
  const
//  ndata =250;
  fs    = 250;

var
  Form1: TForm1;
  dd,h,g,Hw,Gw,data, datapanjang    : array[-1000..30000] of extended;
  qj,Q                              : array[0..5,-1000..1000]of extended;
  dataoutput                        : array [0..10000] of extended;
  hasilkonvolusi,hasildeteksi       : array [1..5,0..10000]of extended;
  reG,imG,reH,imH                   : extended;
  ndata, ndatapanjang               : integer;

implementation

{$R *.dfm}

procedure TForm1.openfile;               //open file txt
var
  F: TextFile;
  i: Integer;
  OpenDialog: TOpenDialog;
begin
  Series5.Clear;
  openDialog := TOpenDialog.Create(self);            // Create the open dialog object
  openDialog.Filter := 'Text files|*.txt';           // Allow only .txt files to be selected

  if openDialog.Execute then
  begin
    AssignFile(F, openDialog.FileName);
    Reset(F);
    i:=0;
    readln(F);
    readln(F);
    while not EOF(F) do
    begin
      readln(F, i, datapanjang[i]);
      Series5.AddXY(i,datapanjang[i]);
     // if i = 249 then
      //break;
    end;
    CloseFile(F);
    Ndatapanjang := i+1;
    //edit1.Text:=inttostr(ndata);
    //edit2.Text:=inttostr(fs);
  end;
end;

procedure TForm1.ScrollBar1Change(Sender: TObject);
begin
series6.Clear;
  scrollbar1.Max := Ndatapanjang;
  series6.AddXY(scrollbar1.Position,-0.5);
  series6.AddXY(scrollbar1.Position,1.3);
  label4.Caption:= inttostr(scrollbar1.Position);
end;

procedure TForm1.ScrollBar2Change(Sender: TObject);
begin
series7.Clear;
  scrollbar2.Max := Ndatapanjang;
  series7.AddXY(scrollbar2.Position,-0.5);
  series7.AddXY(scrollbar2.Position,1.3);
  label5.Caption:= inttostr(scrollbar2.Position);
end;

procedure TForm1.directdelta;          //impulse response
var i :integer;
begin
  ndata := 250;
  for i:= 0 to ndata-1 do
  begin
    if i = 0 then
    begin
      dd[i] := 1;
      end
      else
      begin
        dd[i] := 0;
      end;
    end;
  end;

procedure TForm1.koefisienfilter;             //koef filter g dan h
var n :integer;
begin
  for n := -2 to 1 do
    begin
      h[n] := (1/8)*(dd[n-1]+3*dd[n]+3*dd[n+1]+dd[n+2]);      //lihat di penurunan rumus
      g[n] := -2*(dd[n]-dd[n+1]);
    end;
end;

procedure TForm1.responfrekuensi;                //resp frekuensi filter
var i,k :integer;
begin
  for I := 0 to fs do
    begin
      reH := 0;
      imH := 0;
      reG := 0;
      imG := 0;
      for k := -2 to 1 do
        begin
          reG := reG+g[k]*cos(k*2*pi*i/fs);        //sqrt (sqr(real) + sqr(img)
          imG := imG+g[k]*sin(k*2*pi*i/fs);
          reH := reH+h[k]*cos(k*2*pi*i/fs);
          imH := imH+h[k]*sin(k*2*pi*i/fs);
        end;
        Hw[i] := sqrt(sqr(reH) + sqr(imH));
        Gw[i] := sqrt(sqr(reG) + sqr(imG));
    end;
end;


procedure TForm1.plotresponfrek;
var
  j,i: Integer;
begin
series10.Clear;
series11.Clear;
series12.Clear;
series13.Clear;
  for j := 1 to 5 do
  begin
    for i := 0 to round(fs/2)-1 do
    begin                                            //Q besar
      Q[1,i] := Gw[i];
      Q[2,i] := Gw[2*i]*Hw[i];
      Q[3,i] := Gw[4*i]*Hw[2*i]*Hw[i];
      Q[4,i] := Gw[8*i]*Hw[4*i]*Hw[2*i]*Hw[i];
      Q[5,i] := Gw[16*i]*Hw[8*i]*Hw[4*i]*Hw[2*i]*Hw[i];
      Series10.AddXY(i,Q[1,i]);                     //plot
      Series11.AddXY(i,Q[2,i]);
      Series12.AddXY(i,Q[3,i]);
      Series13.AddXY(i,Q[4,i]);
      Series30.AddXY(i,Q[5,i]);
    end;
  end;
end;

procedure TForm1.plotq;             //nilai q, dekomposisi 1 sampai 5
var
  k,j: Integer;
begin
series1.Clear;
series2.Clear;
series3.Clear;
series4.Clear;
series6.Clear;
series7.Clear;
series8.Clear;
series9.Clear;
  for j := 1 to 5 do
  begin
    for k := -(round(power(2,j)) + round(power(2,j-1)-2)) to -(1-round(power(2,j-1))) do
    begin
      if j=1 then        //dekomposisi 1
      begin
        qj[1,k] := -2*(dd[k]-dd[k+1]);
      end
      else if j=2 then      //dekomposisi 2
      begin
        qj[2,k] := (-1/4)*(dd[k-1] + 3*dd[k] + 2*dd[k+1] - 2*dd[k+2]
        - 3*dd[k+3] - dd[k+4]);
      end
      else if j=3 then       //dekomposisi 3
      begin
        qj[3,k] := (-1/32)*(1*dd[k-3] + 3*dd[k-2] + 6*dd[k-1]
        + 10*dd[k] + 11*dd[k+1] + 9*dd[k+2] + 4*dd[k+3] - 4*dd[k+4]
        - 9*dd[k+5] - 11*dd[k+6] - 10*dd[k+7] - 6*dd[k+8] - 3*dd[k+9]
        - 1*dd[k+10]);
      end
      else if j=4 then          //dekomposisi 4
      begin
        qj[4,k] := (-1/256)*(1*dd[k-7] + 3*dd[k-6] + 6*dd[k-5] + 10*dd[k-4]
        + 15*dd[k-3] + 21*dd[k-2] + 28*dd[k-1] + 36*dd[k] + 41*dd[k+1]
        + 43*dd[k+2] + 42*dd[k+3] + 38*dd[k+4] + 31*dd[k+5] + 21*dd[k+6]
        + 8*dd[k+7] - 8*dd[k+8] - 21*dd[k+9] - 31*dd[k+10] - 38*dd[k+11]
        - 42*dd[k+12] - 43*dd[k+13] - 41*dd[k+14] - 36*dd[k+15] - 28*dd[k+16]
        - 21*dd[k+17] - 15*dd[k+18] - 10*dd[k+19] - 6*dd[k+20] - 3*dd[k+21]
        - 1*dd[k+22]);
      end
      else if j=5 then         //dekomposisi 5
      begin
         qj[5,k]:= -1/512*(1*dd[k-15] + 3*dd[k-14] + 6*dd[k-13] + 10*dd[k-12] + 15*dd[k-11]
         +21*dd[k-10] + 28*dd[k-9] + 36*dd[k-8] + 45*dd[k-7] + 55*dd[k-6] + 66*dd[k-5]
         +78*dd[k-4] + 91*dd[k-3] + 105*dd[k-2] + 120*dd[k-1] + 136*dd[k] + 149*dd[k+1]
         +159*dd[k+2] + 166*dd[k+3] + 170*dd[k+4] + 171*dd[k+5] + 169*dd[k+6] + 164*dd[k+7]
         +156*dd[k+8]+ 145*dd[k+9] + 131*dd[k+10] + 114*dd[k+11] + 94*dd[k+12] + 71*dd[k+13]
         +45*dd[k+14] + 16*dd[k+15] - 16*dd[k+16] - 45*dd[k+17] - 71*dd[k+18] -  94*dd[k+19]
         -114*dd[k+20] - 131*dd[k+21] - 145*dd[k+22] - 156*dd[k+23] - 164*dd[k+24] - 169*dd[k+25]
         -171*dd[k+26] - 170*dd[k+27] - 166*dd[k+28] - 159*dd[k+29] - 149*dd[k+30] - 136*dd[k+31]
         -120*dd[k+32] - 105*dd[k+33] - 91*dd[k+34] - 78*dd[k+35] - 66*dd[k+36] - 55*dd[k+37]
         -45*dd[k+38] - 36*dd[k+39] - 28*dd[k+40] - 21*dd[k+41] - 15*dd[k+42] - 10*dd[k+43]
         -6*dd[k+44] - 3*dd[k+45] - 1*dd[k+46]);
      end;
    end;
  end;
end;

procedure Tform1.konvolusi;               //hasil konvolusi
var
  k: Integer;
  i: Integer;
  sum:array [1..5] of extended;
  j: Integer;
begin
  for j := 1 to 5 do
  begin
    for k := 0 to ndata-1 do
    begin
      sum[j]:=0;
      for i := 0 to ndata-1 do
      begin
        sum[j]:=sum[j]+data[i]*qj[j,k-i];         //sigma(input*q)
      end;
      hasilkonvolusi[j,k]:=sum[j];
    end;
  end;
  for j := 1 to 5 do
  begin
    for k := 0 to ndata-1 do
    begin
      if j=1 then
      begin
        chart2.Series[0].AddXY(k,hasilkonvolusi[j,k]);
      end
      else if j=2 then
      begin
        chart3.Series[0].AddXY(k,hasilkonvolusi[j,k]);
      end
      else if j=3 then
      begin
        chart4.Series[0].AddXY(k,hasilkonvolusi[j,k]);
      end
      else if j=4 then
      begin
        chart5.Series[0].AddXY(k,hasilkonvolusi[j,k]);
      end
      else if j=5 then
      begin
        chart7.Series[0].AddXY(k,hasilkonvolusi[j,k]);
      end;
    end;
  end;
end;

procedure tform1.deteksi;
var
  i,j: Integer;
begin
  for i := 1 to 5 do
  begin
    for j := 0 to ndata-1 do
    begin
      hasildeteksi[i,j]:=hasilkonvolusi[i,j];
      hasildeteksi[i,j]:=sqr(hasildeteksi[i,j]);     //squaring
    end;
  end;
end;

procedure tform1.plotsqr;
var
  i,j: Integer;
begin
  for i := 1 to 5 do
  begin
    for j := 0 to ndata-1 do
    begin
      if i=1 then
      begin
        chart2.series[2].addXY(j,hasildeteksi[i,j]);
      end
      else if i=2 then
      begin
        chart3.series[2].addXY(j,hasildeteksi[i,j]);
      end
      else if i=3 then
      begin
        chart4.series[2].addXY(j,hasildeteksi[i,j]);
      end
      else if i=4 then
      begin
        chart5.series[2].addXY(j,hasildeteksi[i,j]);
      end
      else if i=5 then
      begin
        chart7.series[2].addXY(j,hasildeteksi[i,j]);
      end;
    end;
  end;
end;

procedure tform1.movingaverage(panjang:integer);
var i,j,k:integer;
hasildeteksitemp: array [1..5,0..10000] of extended;
begin
    for i := 1 to 5 do
    begin
      for j := 0 to ndata-1 do
      begin
        hasildeteksitemp[i,j]:=hasildeteksi[i,j];
      end;
    end;
    for i := 1 to 5 do
    begin
      for j := 0 to ndata-1 do
      begin
       hasildeteksi[i,j]:=0;
       for k := 0 to panjang do
       begin
         hasildeteksi[i,j]:=hasildeteksi[i,j]+hasildeteksitemp[i,j+k];
       end;
         hasildeteksi[i,j]:=hasildeteksi[i,j]/panjang;
      end;
    end;
end;

procedure tform1.plotMAV;
var
  i,j: Integer;
begin
  for i := 1 to 5 do
  begin
    for j := 0 to ndata-1 do
    begin
      if i=1 then
      begin
        chart2.series[3].addXY(j,hasildeteksi[i,j]);
      end
      else if i=2 then
      begin
        chart3.series[3].addXY(j,hasildeteksi[i,j]);
      end
      else if i=3 then
      begin
        chart4.series[3].addXY(j,hasildeteksi[i,j]);
      end
      else if i=4 then
      begin
        chart5.series[3].addXY(j,hasildeteksi[i,j]);
      end
      else if i=5 then
      begin
        chart7.series[3].addXY(j,hasildeteksi[i,j]);
      end;
    end;
  end;
end;

procedure tform1.tresholding;
var
  i: Integer;
  j: Integer;
begin
  for i := 1 to 5 do
  begin
    for j := 0 to ndata-1 do
    begin
      if i<5 then
      begin
         if hasildeteksi[i,j]>0.5 then      //proses thresholding
         begin
           hasildeteksi[i,j]:=1;
         end
         else
         begin
            hasildeteksi[i,j]:=0;
         end;
      end
      else 
      begin
         if hasildeteksi[i,j]>4.7 then      //proses thresholding
         begin
           hasildeteksi[i,j]:=1;
         end
         else
         begin
            hasildeteksi[i,j]:=0;
         end;
      end;
    end;
  end;
end;

procedure Tform1.plotfinal;                          //finalplot
var
  i,j: Integer;
begin
  chart1.Series[1].Clear;
  chart2.Series[1].Clear;
  chart3.Series[1].Clear;
  chart4.Series[1].Clear;
  chart5.Series[1].Clear;
  for j := 1 to 5 do
  begin
   for i := 0 to ndata-1 do
   begin
    if j=1 then
    begin
      chart2.Series[1].addXY(i,hasildeteksi[j,i]);
    end
    else if j=2 then
    begin
      chart3.Series[1].addXY(i,hasildeteksi[j,i]);
    end
    else if j=3 then
    begin
      chart4.Series[1].addXY(i,hasildeteksi[j,i]);
    end
    else if j=4 then
    begin
      chart5.Series[1].addXY(i,hasildeteksi[j,i]);
      //series32.AddXY(i,hasildeteksi[j,i])
    end
    else if j=5 then
    begin
      chart7.Series[1].addXY(i,hasildeteksi[j,i]);
      series32.AddXY(i,hasildeteksi[j,i-35])
    end;
   end;
  end;
end;

procedure Tform1.plot2;
var
  i,j: Integer;
begin
  form3.chart1.Series[0].Clear;
  form3.chart1.Series[1].Clear;
  form3.chart1.Series[2].Clear;
  form3.chart1.Series[3].Clear;
  form3.chart1.Series[4].Clear;
  form3.chart1.Series[5].Clear;
  form3.Series1.Title:= 'ECG Signal';
  form3.Series2.Title:= 'J=1';
  form3.Series3.Title:= 'J=2';
  form3.Series4.Title:= 'J=3';
  form3.Series5.Title:= 'J=4';
  form3.Series6.Title:= 'J=5';
  for j := 1 to 5 do
  begin
   for i := 0 to ndata-1 do
   begin
    if j=1 then
    begin
      form3.chart1.Series[1].addXY(i,hasildeteksi[j,i]-2);
    end
    else if j=2 then
    begin
      form3.chart1.Series[2].addXY(i,hasildeteksi[j,i]-4);
    end
    else if j=3 then
    begin
      form3.chart1.Series[3].addXY(i,hasildeteksi[j,i]-6);
    end
    else if j=4 then
    begin
      form3.chart1.Series[4].addXY(i,hasildeteksi[j,i]-8);
    end
    else if j=5 then
    begin
      form3.chart1.Series[5].addXY(i,hasildeteksi[j,i-35]);
      form3.chart1.series[0].addXY(i,data[i]+0.35);
    end
   end;
  end;
end;


function Tform1.fungsiand(A,B:extended):extended;
begin
  if (A=1) and (B=1) then
  begin
    result:=1;
  end
  else
  begin
    result:=0;
  end;
end;

procedure TForm1.Button1Click(Sender: TObject);    //open file
begin
  directdelta;
  openfile;
end;

procedure TForm1.Button2Click(Sender: TObject);     //resp freq filter g h
begin
  koefisienfilter;
  responfrekuensi;
  plotresponfrek;
end;

procedure TForm1.Button3Click(Sender: TObject);     //proses konvolusi
begin
  plotq;
  konvolusi;
end;

procedure TForm1.Button4Click(Sender: TObject);       //zero crossing
var
 j:integer;
begin
  deteksi;
  deteksi;
  plotsqr;
  movingaverage(80);
  plotMAV;
  tresholding;
 { for j := 0 to ndata-1 do
  begin
    hasildeteksi[5,j]:=fungsiand(hasildeteksi[1,j],hasildeteksi[2,j]);
    hasildeteksi[5,j]:=fungsiand(hasildeteksi[3,j],hasildeteksi[5,j]);
    hasildeteksi[5,j]:=fungsiand(hasildeteksi[4,j],hasildeteksi[5,j]);
  end; }
  plotfinal;
  plot2;
end;


procedure TForm1.Button5Click(Sender: TObject);
begin
   unit3.Form3.ShowModal;
end;

procedure TForm1.Button6Click(Sender: TObject);
var
batasatas, batasbawah, i,j: integer;
begin
series31.Clear;
    batasbawah:= scrollbar1.Position;
    batasatas:= scrollbar2.Position;
    ndata:= batasatas-batasbawah;
    i:= 0;
    j:= batasbawah;
    while j < batasatas do
    begin
      data[i]:= datapanjang[j];
      j:= j+1;
      i:= i+1;
    end;
    for i := 0 to ndata do
    begin
      series31.AddXY(i,data[i]+0.35);
    end;
    edit1.Text:=inttostr(ndata);
    edit2.Text:=inttostr(fs);
end;

end.
