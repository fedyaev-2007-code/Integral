program lab3;
uses
  Crt, Math;

type
  TMenu = (mInput, mStep, mCalc, mError, mExit);

var
  menuPos: TMenu;
  a, b, h, Integral, Exact: double;
  originalA, originalB: double;
  n: integer;
  calculated: boolean;

function NiceNumber(x: double): string;
var
  s: string;
  i: integer;
begin
  Str(x:0:10, s);
  i := Length(s);
  while (i > 1) and (s[i] = '0') do
  begin
    if s[i-1] <> '.' then
    begin
      Delete(s, i, 1);
      i := i - 1;
    end
    else Break;
  end;
  if (Length(s) > 0) and (s[Length(s)] = '.') then
    Delete(s, Length(s), 1);
  NiceNumber := s;
end;

function F(x: double): double;
begin
  F := 2*x*x*x - 2*x*x + 2;
end;

function Primitive(x: double): double;
begin
  Primitive := 0.5*x*x*x*x - (2/3)*x*x*x + 2*x;
end;

function Simpson(l, r: double; steps: integer): double;
var
  sum, x, step: double;
  i: integer;
begin
  if steps < 2 then steps := 2;
  if steps mod 2 <> 0 then steps := steps + 1;
  step := (r - l) / steps;
  sum := F(l) + F(r);
  for i := 1 to steps div 2 do
  begin
    x := l + (2*i - 1)*step;
    sum := sum + 4*F(x);
  end;
  for i := 1 to (steps div 2 - 1) do
  begin
    x := l + 2*i*step;
    sum := sum + 2*F(x);
  end;
  Simpson := (step / 3) * sum;
end;

procedure EnterBounds;
var
  tempA, tempB: double;
  adjusted: boolean;
begin
  ClrScr;
  writeln('=== ВВОД ГРАНИЦ ===');
  writeln('Функция: 2x^3 - 2x^2 + 2');
  writeln('Положительна при x > -0.75');
  writeln('(Если нижняя граница < -0.75, она будет скорректирована)');
  writeln;
  write('Нижняя граница a = ');
  readln(tempA);
  write('Верхняя граница b = ');
  readln(tempB);
  originalA := tempA;
  originalB := tempB;
  if tempA <= tempB then
  begin
    a := tempA;
    b := tempB;
  end
  else
  begin
    a := tempB;
    b := tempA;
    writeln('Замечание: границы поменяны местами');
  end;
  if a = b then
  begin
    writeln('Границы равны, площадь = 0');
    h := 0;
    n := 2;
  end
  else
  begin
    adjusted := false;
    if a < -0.75 then
    begin
      writeln('Замечание: нижняя граница a = ', NiceNumber(a), ' < -0.75');
      writeln('Корректируем a до -0.75 для положительности функции');
      a := -0.75;
      adjusted := true;
    end;
    if b < a then
    begin
      writeln('Внимание: после коррекции границы стали некорректными!');
      writeln('Верхняя граница должна быть больше нижней.');
      writeln('Нажмите Enter для повторного ввода...');
      readln;
      Exit;
    end;
  end;
  calculated := false;
  writeln;
  writeln('Введенные значения: a = ', NiceNumber(originalA), ', b = ', NiceNumber(originalB));
  if adjusted then
    writeln('(Нижняя граница скорректирована для положительности функции)');
  writeln('Нажмите Enter...');
  readln;
end;

procedure EnterStep;
begin
  ClrScr;
  writeln('=== ВВОД ШАГА ===');
  if a = b then
  begin
    writeln('Границы равны, шаг не требуется');
    h := 0;
    n := 2;
    writeln('Нажмите Enter...');
    readln;
    Exit;
  end;
  write('Количество разбиений n (четное, >=2): ');
  readln(n);
  if n < 2 then n := 2;
  if n mod 2 <> 0 then n := n + 1;
  h := (b - a) / n;
  calculated := false;
  writeln('Установлено: n = ', n, ', h = ', NiceNumber(h));
  writeln('Нажмите Enter...');
  readln;
end;

procedure Calculate;
begin
  ClrScr;
  writeln('=== РАСЧЕТ ===');
  if a = b then
  begin
    Integral := 0;
    Exact := 0;
    calculated := true;
    writeln('Площадь = 0 (границы равны)');
    writeln('Нажмите Enter...');
    readln;
    Exit;
  end;
  if n = 0 then
  begin
    writeln('Сначала введите шаг');
    writeln('Нажмите Enter...');
    readln;
    Exit;
  end;
  Integral := Simpson(a, b, n);
  Exact := Primitive(b) - Primitive(a);
  calculated := true;
  writeln('Результат:');
  writeln('Приближенно: ', NiceNumber(Integral));
  writeln('Точно:       ', NiceNumber(Exact));
  writeln;
  writeln('Параметры расчета:');
  writeln('  Границы: a = ', NiceNumber(originalA), ', b = ', NiceNumber(originalB));
  if originalA < -0.75 then
    writeln('  (Нижняя граница скорректирована для положительности функции)');
  writeln('  n = ', n, ', h = ', NiceNumber(h));
  writeln('Нажмите Enter...');
  readln;
end;

procedure ShowError;
var
  absErr, relErr: double;
begin
  ClrScr;
  writeln('=== ПОГРЕШНОСТЬ ===');
  if not calculated then
  begin
    writeln('Сначала выполните расчет');
    writeln('Нажмите Enter...');
    readln;
    Exit;
  end;
  if a = b then
  begin
    writeln('Абсолютная погрешность: 0');
    writeln('Относительная погрешность: 0%');
    writeln('Нажмите Enter...');
    readln;
    Exit;
  end;
  absErr := Abs(Exact - Integral);
  if Exact <> 0 then
    relErr := (absErr / Abs(Exact)) * 100
  else
    relErr := 0;
  writeln('Абсолютная погрешность: ', NiceNumber(absErr));
  writeln('Относительная погрешность: ', NiceNumber(relErr), '%');
  writeln;
  writeln('Нажмите Enter...');
  readln;
end;

procedure ShowMenu;
begin
  ClrScr;
  writeln('=== ПЛОЩАДЬ ПОД КРИВОЙ ===');
  writeln('Функция: 2x^3 - 2x^2 + 2');
  writeln('(Положительна при x > -0.75)');
  writeln;
  writeln('Границы: a = ', NiceNumber(originalA), ', b = ', NiceNumber(originalB));
  if originalA < -0.75 then
    writeln('(Нижняя граница скорректирована для положительности функции)');
  writeln('Шаг: h = ', NiceNumber(h), ' (n = ', n, ')');
  if calculated then
    writeln('Результат: ', NiceNumber(Integral));
  writeln;
  if menuPos = mInput then write('-> ') else write('   ');
  writeln('1. Ввод границ');
  if menuPos = mStep then write('-> ') else write('   ');
  writeln('2. Шаг интегрирования');
  if menuPos = mCalc then write('-> ') else write('   ');
  writeln('3. Расчет');
  if menuPos = mError then write('-> ') else write('   ');
  writeln('4. Погрешность');
  if menuPos = mExit then write('-> ') else write('   ');
  writeln('5. Выход');
  writeln;
  writeln('Управление: Ц/Ы (W/S) - выбор, Enter - OK');
end;

procedure HandleKey(key: char);
var
  ch: char;
begin
  ch := UpCase(key);
  if (ch = 'W') or (ch = #246) or (ch = 'Ц') then
  begin
    case menuPos of
      mStep: menuPos := mInput;
      mCalc: menuPos := mStep;
      mError: menuPos := mCalc;
      mExit: menuPos := mError;
      mInput: menuPos := mExit;
    end;
  end
  else if (ch = 'S') or (ch = #235) or (ch = 'Ы') then
  begin
    case menuPos of
      mInput: menuPos := mStep;
      mStep: menuPos := mCalc;
      mCalc: menuPos := mError;
      mError: menuPos := mExit;
      mExit: menuPos := mInput;
    end;
  end;
end;

begin
  a := 0;
  b := 1;
  originalA := 0;
  originalB := 1;
  h := 0.1;
  n := 10;
  calculated := false;
  menuPos := mInput;
  repeat
    ShowMenu;
    case ReadKey of
      'w', 'W', #246, 'ц', 'Ц': HandleKey('W');
      's', 'S', #235, 'ы', 'Ы': HandleKey('S');
      #13:
        case menuPos of
          mInput: EnterBounds;
          mStep: EnterStep;
          mCalc: Calculate;
          mError: ShowError;
          mExit: 
            begin
              ClrScr;
              writeln('Выход из программы');
              Break;
            end;
        end;
    end;
  until false;

end.
