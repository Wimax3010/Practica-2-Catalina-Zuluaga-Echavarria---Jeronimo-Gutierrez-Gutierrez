% =============================================
%          CATÁLOGO DE VEHÍCULOS
% =============================================
% Aqui definimos las caracteristicas de los vehículos, tambien están agrupados por marca para 
% facilitar su lectura


% ---------- TOYOTA ----------
vehicle(toyota, corolla, sedan, 22000, 2023).
vehicle(toyota, camry, sedan, 26000, 2022).
vehicle(toyota, rav4, suv, 28000, 2022).
vehicle(toyota, yaris, sedan, 20000, 2022).
vehicle(toyota, highlander, suv, 20000, 2023).
vehicle(toyota, tundra, pickup, 45000, 2023).
vehicle(toyota, prius, hybrid, 27000, 2023).
vehicle(toyota, supra, sport, 52000, 2022).
*
% ---------- FORD ----------
vehicle(ford, mustang, sport, 45000, 2023).
vehicle(ford, explorer, suv, 35000, 2022).
vehicle(ford, f150, pickup, 38000, 2023).
vehicle(ford, bronco, suv, 42000, 2023).
vehicle(ford, ranger, pickup, 34000, 2022).
vehicle(ford, fusion, sedan, 25000, 2022).
vehicle(ford, edge, suv, 37000, 2022).
vehicle(ford, gt, sport, 120000, 2022).

% ---------- BMW ----------
vehicle(bmw, x5, suv, 60000, 2021).
vehicle(bmw, serie3, sedan, 42000, 2023).
vehicle(bmw, z4, sport, 55000, 2022).
vehicle(bmw, x3, suv, 50000, 2023).
vehicle(bmw, serie1, hatchback, 33000, 2022).
vehicle(bmw, m3, sport, 70000, 2023).
vehicle(bmw, x7, suv, 85000, 2023).
vehicle(bmw, i4, electric, 56000, 2023).

% ---------- HONDA ----------
vehicle(honda, civic, sedan, 24000, 2023).
vehicle(honda, accord, sedan, 28000, 2023).
vehicle(honda, crv, suv, 31000, 2022).
vehicle(honda, pilot, suv, 39000, 2023).
vehicle(honda, ridgeline, pickup, 37000, 2022).
vehicle(honda, nsx, sport, 155000, 2022).



% =============================================
%       PREDICADOS BÁSICOS DE FILTRADO
%
% codigo incluido en las instrucciones de la practica
% =============================================

%  Filtrar los vehículos que cumplen con el presupuesto
meet_budget(Reference, BudgetMax) :-
    vehicle(_, Reference, _, Price, _),
    Price =< BudgetMax.

% 2. Vehículos Toyota SUV bajo $30k // lista a todos los vehículos Toyota que son SUV y cuestan menos de $30,000
toyota_suv_under_30k(Results) :-
    findall((Reference, Price, Year), (vehicle(toyota, Reference, suv, Price, Year), Price =< 30000), Results).

% 3. Agrupar vehículos Ford por tipo y año 
ford_grouped_by_type_year(GroupedResults) :-
    bagof((Type, Reference), 
          Precio^Anio^vehicle(ford, Reference, Type, Precio, Anio), 
                                                                            
          GroupedResults).

%anidamos las variables Precio y Anio para que no afecten al agrupamiento

% 4. Reporte agrupado por marca y tipo

inventory_grouped_by_brand_type(GroupedInventory) :-
    bagof((Brand, Type, Ref), 
          Price^Year^vehicle(Brand, Ref, Type, Price, Year), 
          GroupedInventory).


% =============================================
% GENERACIÓN DE REPORTES AVANZADOS
% =============================================

% Reporte principal con límite de presupuesto
generate_report(Brand, Type, Budget, Result) :-
    %hay que poner el limite del budget para poner que funcione
    % Obtener vehículos que cumplen los criterios
    findall((Ref, Price), 
            (vehicle(Brand, Ref, Type, Price, _), 
             Price =< Budget),
            FilteredVehicles),
    
    % Ordenar por precio (más baratos primero)
    sort_by_price(FilteredVehicles, SortedVehicles),
    
    % Aplicar límite total de inventario ($1,000,000)
    apply_inventory_limit(SortedVehicles, 1000000, Result).


% Ordenar vehículos por precio ascendente
sort_by_price(Vehicles, Sorted) :- %escribir ls lista de vehiculos con el precio manualmente
%cuando lo vayamos a utilizar sort_by_price[(rav4,28000),(yaris,20,000)], Sorted).
    predsort(compare_prices, Vehicles, Sorted).%aqui llamamos a la función a compare_princes y luego se le aplica a vehicles y sorted

compare_prices(Order, (_, Price1), (_, Price2)) :-
    compare(Order, Price1, Price2). % se utiliza este predicado para comparar los precios


% =============================================
% PREDICADOS PARA CONSULTAS GENERALES 
% =============================================


%  Vehículos por marca, aqui podemos buscar los vehiculos de una marca especifica
vehicles_by_brand(Brand, Results) :-
    findall((Ref, Type, Price, Year), vehicle(Brand, Ref, Type, Price, Year),  Results).

% Vehículos por tipo, podemos buscar los vehiculos de un tipo especifico
vehicles_by_type(Type, Results) :-
    findall((Brand, Ref, Price, Year),  vehicle(Brand, Ref, Type, Price, Year),  Results).

% Vehículos por año mínimo
vehicles_by_min_year(MinYear, Results) :-
     findall((Brand, Ref, Type, Price), (vehicle(Brand, Ref, Type, Price, Year), Year >= MinYear), Results).

% =============================================
% CASOS DE PRUEBA ESPECÍFICOS
%
% Aqui definimos los casos de prueba específicos pedidos en la practica
% =============================================

% Caso Toyota SUV bajo $30,000
test_case_1 :-
    writeln('CASO 1 Toyota SUV < $30,000 ==='),
    toyota_suv_under_30k(Results),
    writeln(Results).

% Caso Ford agrupado por tipo y año
test_case_2 :-
    writeln('CASO 2 Ford agrupado por tipo y año ==='),
    ford_grouped_by_type_year(Results),
    writeln(Results).

% Caso Valor total de Sedanes sin exceder $500,000
test_case_3 :-
    writeln('CASO 3 Valor total de Sedanes <= $500,000 ==='),
    calculate_total_value(sedan, 500000, TotalValue),
    format('Valor total: $~d~n', [TotalValue]),
    (TotalValue =< 500000 ->
        writeln('✅ Dentro del presupuesto')
    ;
        writeln('❌ Excede el presupuesto')
    ).

% =============================================
% INTERFAZ PRINCIPAL Y CONSULTAS
% =============================================

% Ejecutar todos los casos de prueba ya definidos arriba
ejecuta_tests :-
    test_case_1, nl,
    test_case_2, nl,
    test_case_3, nl,
    writeln('Todos los tests completados').

% Consulta interactiva para generar reportes
consult_report(Brand, Type, Budget) :-
    format('=== REPORTE: ~w ~w <= $~d ===~n', [Brand, Type, Budget]),
    generate_report(Brand, Type, Budget, Results),
    (Results = [] ->
        writeln('No se encontraron vehículos que cumplan los criterios')
    ;
        format('Vehículos encontrados: ~w~n', [Results]),
        
        % Calcular valor total del reporte v
        findall(Price, 
                (member(Ref, Results), vehicle(Brand, Ref, Type, Price, _)), 
                Prices),
        sum_list(Prices, Total),
        format('Valor total del inventario: $~d~n', [Total])
    ).

% Menú principal de consultas
menu_general :-
    writeln(''),
    writeln('=== CONSULTAS DISPONIBLES ==='),
    writeln('1. ejecutar_tests -Ejecutar casos de prueba'),
    writeln(''),
    writeln('2. consult_report(Marca, Tipo, Presupuesto) - reporte de vehículos según criterios'),
    writeln(''),
    writeln('3. vehicles_by_brand(Marca, Resultados) - buscar vehículos por marca'),
    writeln(''),
    writeln('4. vehicles_by_type(Tipo, Resultados) - buscar vehículos por tipo'),
    writeln(''),
    writeln('5. inventory_grouped_by_brand_type(Resultados) - reporte agrupado por marca y tipo'),
    writeln('').

% Predicado de inicio
inicio :-
    writeln('🚗 SISTEMA DE GESTIÓN DE VEHÍCULOS - PROLOG 🚗'),
    writeln(''),
    menu_general.