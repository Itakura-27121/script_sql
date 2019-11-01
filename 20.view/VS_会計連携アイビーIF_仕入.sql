--*************************************************************
--****** 僆僽僕僃僋僩 : 價儏乕 [dbo].[VS_夛寁楢実傾僀價乕IF_巇擖]
--****** 峏怴棜楌     : Rev 13.7.4  怴婯嶌惉 楅栘
--****** 峏怴棜楌     : Rev 13.10.31  VM_揦曑巊梡怘嵽堦棗傪攑巭(儗僗億儞僗懳嶔) 嶳懞
--****** 峏怴棜楌     : Rev 14.01.27  徚旓惻偑惓偟偔弌椡偝傟側偄僶僌廋惓 嶳懞
--****** 峏怴棜楌     : Rev 15.08.06  杮斣偲偺嵎堎偑偁偭偨偺偱杮斣傛傝斀塮 嶳懞
--****** 峏怴棜楌     : Rev 15.08.07  僞僀儉傾僂僩懳墳 楅栘
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_夛寁楢実傾僀價乕IF_巇擖') and sysstat & 0xf = 2)
	drop view VS_夛寁楢実傾僀價乕IF_巇擖
GO

CREATE VIEW VS_夛寁楢実傾僀價乕IF_巇擖

AS

SELECT 婇嬈CD
     , Convert(Varchar, 揱昜擔晅, 112) AS 揱昜擔晅
     , 揱昜斣崋
     , 巇擖愭CD
     , 帺幮巇擖愭CD
     , 帺幮娗棟揦曑CD
     , 庢堷嬫暘
     , 揦曑CD
     , 晹栧CD
     , CASE WHEN 揱昜嬫暘 = 1 THEN -1 ELSE 1 END * SUM(揱昜崌寁嬥妟) AS 揱昜崌寁嬥妟
     , (SELECT CASE WHEN 怴徚旓惻奐巒擔 <= Convert(Varchar, 揱昜擔晅, 111) THEN 怴徚旓惻棪 ELSE 媽徚旓惻棪 END FROM  M_狠嫩百 WHERE ID = 1) AS 徚旓惻棪
     , CASE WHEN 揱昜嬫暘 = 1 THEN -1 ELSE 1 END * Convert(Numeric,SUM(揱昜奜惻徚旓惻嬥妟)) AS 揱昜奜惻徚旓惻嬥妟
     , 揱昜嬫暘
     , 壢栚CD
     , Convert(Varchar, 揱昜擔晅, 111) AS 惛嶼巇擖擔
  FROM (SELECT WK_MAIN.婇嬈CD
             , DateAdd(d, -1, DateAdd(m, 1, Convert(Datetime, Left(WK_MAIN.惛嶼巇擖擔, 8) + '01'))) AS 揱昜擔晅
             , Right(Left(Replace(WK_MAIN.惛嶼巇擖擔, '/', ''), 6), 4) + '01' AS 揱昜斣崋
             , WK_MAIN.巇擖愭CD
             , CASE WHEN IsNull(M_婇嬈巇擖愭.帺幮巇擖愭CD, '') = '' THEN Convert(Varchar, WK_MAIN.巇擖愭CD) ELSE M_婇嬈巇擖愭.帺幮巇擖愭CD END AS 帺幮巇擖愭CD
             , CASE WHEN IsNull(M_揦曑徻嵶.帺幮娗棟揦曑CD, 0) = 0 THEN WK_MAIN.揦曑CD ELSE M_揦曑徻嵶.帺幮娗棟揦曑CD END AS 帺幮娗棟揦曑CD
             , CASE WHEN M_壢栚.宱旓嬫暘 = 1 THEN '1' ELSE '0' END + Convert(Varchar, WK_MAIN.揱昜嬫暘) AS 庢堷嬫暘
             , WK_MAIN.揦曑CD
             , WK_MAIN.晹栧CD
             , WK_MAIN.巇擖嬥妟 AS 揱昜崌寁嬥妟
             --, (SELECT CASE WHEN 怴徚旓惻奐巒擔 <= WK_MAIN.惛嶼巇擖擔 THEN 怴徚旓惻棪 ELSE 媽徚旓惻棪 END FROM  M_狠嫩百 WHERE ID = 1) AS 徚旓惻棪
             , WK_MAIN.揱昜奜惻徚旓惻嬥妟
             , WK_MAIN.揱昜嬫暘
             , WK_MAIN.惛嶼巇擖擔
             , CASE WHEN WK_MAIN.壢栚CD <> M_戝暘椶.壢栚CD
                    THEN WK_MAIN.壢栚CD
                    ELSE IsNull(M_壢栚曄姺A.曄姺屻壢栚CD, IsNull(M_壢栚曄姺B.曄姺屻壢栚CD, IsNull(M_壢栚曄姺C.曄姺屻壢栚CD, IsNull(M_壢栚曄姺D.曄姺屻壢栚CD, WK_MAIN.壢栚CD))))
                END AS 壢栚CD
          FROM (--仴仴仴 徚旓惻柍偟揱昜 仴仴仴
                SELECT S_巇擖揱昜HF.婇嬈CD
                     , S_巇擖揱昜HF.揦曑CD
                     , S_巇擖揱昜HF.晹栧CD
                     , S_巇擖揱昜HF.巇擖愭CD
                     , S_巇擖揱昜HF.壢栚CD
                     , CASE WHEN S_巇擖揱昜HF.揱昜嬫暘 = 2 THEN 1 ELSE S_巇擖揱昜HF.揱昜嬫暘 END AS 揱昜嬫暘
                     , S_巇擖揱昜HF.惛嶼巇擖擔
                     , S_巇擖揱昜HF.婇嬈揱昜斣崋
                     , 0 AS 揱昜奜惻徚旓惻嬥妟
                     , S_巇擖揱昜MF.峴斣崋
                     , S_巇擖揱昜MF.巇擖嬥妟
                     , S_巇擖揱昜MF.婇嬈怘嵽CD
                  FROM WS_夛寁楢実傾僀價乕IF_巇擖 S_巇擖揱昜HF
                  LEFT JOIN 
                       S_巇擖揱昜MF
                    ON S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                   AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋
                 WHERE S_巇擖揱昜HF.揱昜奜惻徚旓惻嬥妟 = 0
                --仴仴仴 徚旓惻桳傝 偐偮 1峴偺傒偺揱昜 仴仴仴
                 UNION 
                SELECT S_巇擖揱昜HF.婇嬈CD
                     , S_巇擖揱昜HF.揦曑CD
                     , S_巇擖揱昜HF.晹栧CD
                     , S_巇擖揱昜HF.巇擖愭CD
                     , S_巇擖揱昜HF.壢栚CD
                     , CASE WHEN S_巇擖揱昜HF.揱昜嬫暘 = 2 THEN 1 ELSE S_巇擖揱昜HF.揱昜嬫暘 END AS 揱昜嬫暘
                     , S_巇擖揱昜HF.惛嶼巇擖擔
                     , S_巇擖揱昜HF.婇嬈揱昜斣崋
                     , S_巇擖揱昜HF.揱昜奜惻徚旓惻嬥妟
                     , 1 AS 峴斣崋
                     , S_巇擖揱昜MF.巇擖嬥妟
                     , S_巇擖揱昜MF.婇嬈怘嵽CD
                  FROM WS_夛寁楢実傾僀價乕IF_巇擖 S_巇擖揱昜HF
                  LEFT JOIN 
                       S_巇擖揱昜MF
                    ON S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                   AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋
                 WHERE S_巇擖揱昜HF.揱昜奜惻徚旓惻嬥妟 <> 0
                   AND NOT EXISTS (SELECT 'X'
                                     FROM S_巇擖揱昜MF
                                    WHERE S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                                      AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋
                                      AND S_巇擖揱昜MF.峴斣崋 = 2)

                --仴仴仴 徚旓惻桳傝 偐偮 暋悢峴揱昜(2峴栚埲崀) 仴仴仴
                 UNION 
                SELECT S_巇擖揱昜HF.婇嬈CD
                     , S_巇擖揱昜HF.揦曑CD
                     , S_巇擖揱昜HF.晹栧CD
                     , S_巇擖揱昜HF.巇擖愭CD
                     , S_巇擖揱昜HF.壢栚CD
                     , CASE WHEN S_巇擖揱昜HF.揱昜嬫暘 = 2 THEN 1 ELSE S_巇擖揱昜HF.揱昜嬫暘 END AS 揱昜嬫暘
                     , S_巇擖揱昜HF.惛嶼巇擖擔
                     , S_巇擖揱昜HF.婇嬈揱昜斣崋
                     , CASE WHEN M_嬈幰婇嬈怘嵽.徚旓惻嬫暘 = 0
                            THEN ROUND(巇擖嬥妟 * (CASE WHEN M_狠嫩百.怴徚旓惻奐巒擔 <= S_巇擖揱昜HF.惛嶼巇擖擔 THEN M_狠嫩百.怴徚旓惻棪 ELSE M_狠嫩百.媽徚旓惻棪 END) / 100, 0)
                            ELSE 0
                        END AS 揱昜奜惻徚旓惻嬥妟
                     , S_巇擖揱昜MF.峴斣崋
                     , S_巇擖揱昜MF.巇擖嬥妟
                     , S_巇擖揱昜MF.婇嬈怘嵽CD
                  FROM WS_夛寁楢実傾僀價乕IF_巇擖 S_巇擖揱昜HF
                  LEFT JOIN 
                       S_巇擖揱昜MF
                    ON S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                   AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋
                  LEFT JOIN
                       M_嬈幰婇嬈怘嵽
                    ON S_巇擖揱昜MF.婇嬈CD = M_嬈幰婇嬈怘嵽.婇嬈CD
                   AND S_巇擖揱昜MF.婇嬈怘嵽CD = M_嬈幰婇嬈怘嵽.婇嬈怘嵽CD
                   AND S_巇擖揱昜MF.嬈幰怘嵽CD = M_嬈幰婇嬈怘嵽.嬈幰怘嵽CD
                   AND S_巇擖揱昜HF.巇擖愭CD = M_嬈幰婇嬈怘嵽.嬈幰CD
                  LEFT JOIN
                       M_狠嫩百
                    ON M_狠嫩百.ID = 1
                 WHERE S_巇擖揱昜HF.揱昜奜惻徚旓惻嬥妟 <> 0
                   AND EXISTS (SELECT 'X'
                                 FROM S_巇擖揱昜MF
                                WHERE S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                                  AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋
                                  AND S_巇擖揱昜MF.峴斣崋 = 2)
                   AND 峴斣崋 >= 2
                --仴仴仴 徚旓惻桳傝 偐偮 暋悢峴揱昜(1峴栚偺傒) 仴仴仴
                 UNION 
                SELECT S_巇擖揱昜HF.婇嬈CD
                     , S_巇擖揱昜HF.揦曑CD
                     , S_巇擖揱昜HF.晹栧CD
                     , S_巇擖揱昜HF.巇擖愭CD
                     , S_巇擖揱昜HF.壢栚CD
                     , CASE WHEN S_巇擖揱昜HF.揱昜嬫暘 = 2 THEN 1 ELSE S_巇擖揱昜HF.揱昜嬫暘 END AS 揱昜嬫暘
                     , S_巇擖揱昜HF.惛嶼巇擖擔
                     , S_巇擖揱昜HF.婇嬈揱昜斣崋
                     , S_巇擖揱昜HF.揱昜奜惻徚旓惻嬥妟
                        - SUM(ROUND(((CASE WHEN M_嬈幰婇嬈怘嵽.徚旓惻嬫暘 = 0
                                         THEN S_巇擖揱昜MF.巇擖嬥妟
                                         ELSE 0 END) * (CASE WHEN M_狠嫩百.怴徚旓惻奐巒擔 <= S_巇擖揱昜HF.惛嶼巇擖擔 THEN M_狠嫩百.怴徚旓惻棪 ELSE M_狠嫩百.媽徚旓惻棪 END) / 100), 0)) AS 揱昜奜惻徚旓惻嬥妟
                     , 1 AS 峴斣崋
                     , S_巇擖揱昜MF_1峴栚.巇擖嬥妟
                     , S_巇擖揱昜MF_1峴栚.婇嬈怘嵽CD
                  FROM WS_夛寁楢実傾僀價乕IF_巇擖 S_巇擖揱昜HF
                  LEFT JOIN 
                       S_巇擖揱昜MF S_巇擖揱昜MF_1峴栚
                    ON S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF_1峴栚.婇嬈CD
                   AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF_1峴栚.婇嬈揱昜斣崋
                   AND S_巇擖揱昜MF_1峴栚.峴斣崋 = 1
                  LEFT JOIN 
                       S_巇擖揱昜MF
                    ON S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                   AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋
                   AND S_巇擖揱昜MF.峴斣崋 >= 2
                  LEFT JOIN
                       M_嬈幰婇嬈怘嵽
                    ON S_巇擖揱昜MF.婇嬈CD = M_嬈幰婇嬈怘嵽.婇嬈CD
                   AND S_巇擖揱昜MF.嬈幰怘嵽CD = M_嬈幰婇嬈怘嵽.嬈幰怘嵽CD
                   AND S_巇擖揱昜MF.婇嬈怘嵽CD = M_嬈幰婇嬈怘嵽.婇嬈怘嵽CD
                   AND S_巇擖揱昜HF.巇擖愭CD = M_嬈幰婇嬈怘嵽.嬈幰CD
                  LEFT JOIN
                       M_狠嫩百
                    ON M_狠嫩百.ID = 1
                 WHERE S_巇擖揱昜HF.揱昜奜惻徚旓惻嬥妟 <> 0
                   AND EXISTS (SELECT 'X'
                                 FROM S_巇擖揱昜MF
                                WHERE S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                                  AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋
                                  AND S_巇擖揱昜MF.峴斣崋 = 2)
                 GROUP BY
                       S_巇擖揱昜HF.婇嬈CD
                     , S_巇擖揱昜HF.揦曑CD
                     , S_巇擖揱昜HF.晹栧CD
                     , S_巇擖揱昜HF.壢栚CD
                     , S_巇擖揱昜HF.巇擖愭CD
                     , CASE WHEN S_巇擖揱昜HF.揱昜嬫暘 = 2 THEN 1 ELSE S_巇擖揱昜HF.揱昜嬫暘 END
                     , S_巇擖揱昜HF.惛嶼巇擖擔
                     , S_巇擖揱昜HF.婇嬈揱昜斣崋
                     , S_巇擖揱昜HF.惛嶼巇擖擔,S_巇擖揱昜HF.揱昜奜惻徚旓惻嬥妟
                     , S_巇擖揱昜MF_1峴栚.巇擖嬥妟
                     , S_巇擖揱昜MF_1峴栚.婇嬈怘嵽CD
               ) WK_MAIN
          LEFT JOIN
               M_婇嬈巇擖愭
            ON WK_MAIN.婇嬈CD = M_婇嬈巇擖愭.婇嬈CD
           AND WK_MAIN.巇擖愭CD = M_婇嬈巇擖愭.巇擖愭CD
          LEFT JOIN
               M_婇嬈怘嵽
            ON WK_MAIN.婇嬈CD = M_婇嬈怘嵽.婇嬈CD
           AND WK_MAIN.婇嬈怘嵽CD = M_婇嬈怘嵽.婇嬈怘嵽CD
          LEFT JOIN
               M_戝暘椶
            ON M_婇嬈怘嵽.婇嬈CD = M_戝暘椶.婇嬈CD
           AND M_婇嬈怘嵽.戝暘椶CD = M_戝暘椶.戝暘椶CD
          LEFT JOIN
               M_揦曑徻嵶
            ON WK_MAIN.婇嬈CD = M_揦曑徻嵶.婇嬈CD
           AND WK_MAIN.揦曑CD = M_揦曑徻嵶.揦曑CD
          LEFT JOIN
               M_壢栚曄姺愝掕 M_壢栚曄姺A
            ON WK_MAIN.婇嬈CD      = M_壢栚曄姺A.婇嬈CD
           AND WK_MAIN.揦曑CD      = M_壢栚曄姺A.揦曑CD
           AND WK_MAIN.晹栧CD      = M_壢栚曄姺A.晹栧CD
           AND M_婇嬈怘嵽.戝暘椶CD = M_壢栚曄姺A.戝暘椶CD
           AND M_婇嬈怘嵽.拞暘椶CD = M_壢栚曄姺A.拞暘椶CD
          LEFT JOIN
               M_壢栚曄姺愝掕 M_壢栚曄姺B
            ON WK_MAIN.婇嬈CD       = M_壢栚曄姺B.婇嬈CD
           AND WK_MAIN.揦曑CD       = M_壢栚曄姺B.揦曑CD
           AND WK_MAIN.晹栧CD       = M_壢栚曄姺B.晹栧CD
           AND M_婇嬈怘嵽.戝暘椶CD  = M_壢栚曄姺B.戝暘椶CD
           AND M_壢栚曄姺B.拞暘椶CD = 0
          LEFT JOIN
               M_壢栚曄姺愝掕 M_壢栚曄姺C
            ON WK_MAIN.婇嬈CD      = M_壢栚曄姺C.婇嬈CD
           AND M_壢栚曄姺C.揦曑CD  = 0
           AND WK_MAIN.晹栧CD      = M_壢栚曄姺C.晹栧CD
           AND M_婇嬈怘嵽.戝暘椶CD = M_壢栚曄姺C.戝暘椶CD
           AND M_婇嬈怘嵽.拞暘椶CD = M_壢栚曄姺C.拞暘椶CD
          LEFT JOIN
               M_壢栚曄姺愝掕 M_壢栚曄姺D
            ON WK_MAIN.婇嬈CD       = M_壢栚曄姺D.婇嬈CD
           AND M_壢栚曄姺D.揦曑CD   = 0
           AND WK_MAIN.晹栧CD       = M_壢栚曄姺D.晹栧CD
           AND M_婇嬈怘嵽.戝暘椶CD  = M_壢栚曄姺D.戝暘椶CD
           AND M_壢栚曄姺D.拞暘椶CD = 0
          LEFT JOIN
               M_壢栚
            ON WK_MAIN.婇嬈CD = M_壢栚.婇嬈CD
           AND CASE WHEN WK_MAIN.壢栚CD <> M_戝暘椶.壢栚CD
                    THEN WK_MAIN.壢栚CD
                    ELSE IsNull(M_壢栚曄姺A.曄姺屻壢栚CD, IsNull(M_壢栚曄姺B.曄姺屻壢栚CD, IsNull(M_壢栚曄姺C.曄姺屻壢栚CD, IsNull(M_壢栚曄姺D.曄姺屻壢栚CD, WK_MAIN.壢栚CD))))
                END = M_壢栚.壢栚CD
       ) WK_MAIN2
 GROUP BY
       婇嬈CD
     , 揱昜擔晅
     , 揱昜斣崋
     , 巇擖愭CD
     , 帺幮巇擖愭CD
     , 帺幮娗棟揦曑CD
     , 庢堷嬫暘
     , 揦曑CD
     , 晹栧CD
     , 揱昜嬫暘
     , 壢栚CD



GO
