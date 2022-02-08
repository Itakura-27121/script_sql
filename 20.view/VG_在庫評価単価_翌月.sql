if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VG_嵼屔昡壙扨壙_梻寧]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VG_嵼屔昡壙扨壙_梻寧]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  僆僽僕僃僋僩: [VG_嵼屔昡壙扨壙_梻寧]
 *  旛峫        : 
 *  峏怴棜楌    : 2022/02/08 僜乕僗僐乕僪娗棟壓偵側偐偭偨偨傔丄杮斣娐嫬傛傝僐僺乕
 ************************************************************************/

CREATE VIEW [dbo].[VG_嵼屔昡壙扨壙_梻寧]

AS

--仴仴仴仴扨壙寁嶼嬫暘亖0:嵟廔巇擖仴仴仴仴
SELECT G_嵼屔F.婇嬈CD
     , G_嵼屔F.揦曑CD
     , G_嵼屔F.晹栧CD
     , G_嵼屔F.婇嬈怘嵽CD
     , G_嵼屔F.梻寧枛嵟廔巇擖扨壙 AS 扨壙
  FROM G_嵼屔F
  LEFT JOIN
       M_嵼屔狠嫩百
    ON M_嵼屔狠嫩百.婇嬈CD = G_嵼屔F.婇嬈CD
 WHERE M_嵼屔狠嫩百.扨壙寁嶼嬫暘 = 0
--仴仴仴仴扨壙寁嶼嬫暘亖1:寧暿憤暯嬒丄扨壙寁嶼嬫暘2亖0:晹栧扨埵仴仴仴仴
 UNION  
SELECT G_嵼屔F.婇嬈CD
     , G_嵼屔F.揦曑CD
     , G_嵼屔F.晹栧CD
     , G_嵼屔F.婇嬈怘嵽CD
     , ROUND(CASE WHEN (    (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔嬥妟 + G_嵼屔F.梻寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔嬥妟 + G_嵼屔F.梻寧惗嶻擖屔嬥妟) > 0
                        AND (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔悢   + G_嵼屔F.梻寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔悢   + G_嵼屔F.梻寧惗嶻擖屔悢) > 0
                       )
                  THEN --仴仴仴 暘巕乮嬥妟乯 仴仴仴
                       (   --仱仱仱 摉寧枛扞壍嬥妟 仱仱仱
                           ROUND(CASE WHEN (    (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟) > 0
                                            AND (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢) > 0
                                           )
                                      THEN   (CASE WHEN G_嵼屔F.慜寧枛扞壍嬥妟 > 0 THEN G_嵼屔F.慜寧枛扞壍嬥妟 ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟)
                                           / (CASE WHEN G_嵼屔F.慜寧枛扞壍悢   > 0 THEN G_嵼屔F.慜寧枛扞壍悢   ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢)
                                      ELSE G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙
                                  END 
                                  *
                                  (CASE WHEN (G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢)) > 0
                                        THEN (G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢))
                                        ELSE 0
                                    END 
                                   + (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔悢   + G_嵼屔F.梻寧杮晹堏摦擖屔悢 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔悢 + G_嵼屔F.梻寧惗嶻擖屔悢)
                                   )
                                 , 0)
                           +
                           --仱仱仱 梻寧擖屔悢 仱仱仱
                           (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔嬥妟 + G_嵼屔F.梻寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔嬥妟 + G_嵼屔F.梻寧惗嶻擖屔嬥妟)
                       )
                       /
                       --仴仴仴 暘曣乮悢検乯 仴仴仴
                       (   --仱仱仱 摉寧枛扞壍悢 仱仱仱
                           (CASE WHEN (G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢)) > 0
                                 THEN (G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢))
                                 ELSE 0
                             END)
                           +
                           --仱仱仱 梻寧枛扞壍悢 仱仱仱
                           (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔悢   + G_嵼屔F.梻寧杮晹堏摦擖屔悢 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔悢 + G_嵼屔F.梻寧惗嶻擖屔悢)
                        )
                  ELSE CASE WHEN (    (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟) > 0
                                  AND (CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢) > 0
                                 )
                            THEN   (CASE WHEN G_嵼屔F.慜寧枛扞壍嬥妟 > 0 THEN G_嵼屔F.慜寧枛扞壍嬥妟 ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟)
                                 / (CASE WHEN G_嵼屔F.慜寧枛扞壍悢   > 0 THEN G_嵼屔F.慜寧枛扞壍悢   ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢)
                            ELSE G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙
                        END 
              END 
             , 2) AS 扨壙
  FROM G_嵼屔F
  LEFT JOIN
       M_揦曑
    ON M_揦曑.婇嬈CD = G_嵼屔F.婇嬈CD
   AND M_揦曑.揦曑CD = G_嵼屔F.揦曑CD
  LEFT JOIN
       M_嵼屔狠嫩百
    ON M_嵼屔狠嫩百.婇嬈CD = G_嵼屔F.婇嬈CD
 WHERE M_嵼屔狠嫩百.扨壙寁嶼嬫暘 = 1
   AND M_嵼屔狠嫩百.扨壙寁嶼嬫暘2 = 0 
--仴仴仴仴扨壙寁嶼嬫暘亖1:寧暿憤暯嬒丄扨壙寁嶼嬫暘2亖1:揦曑扨埵仴仴仴仴
 UNION  
SELECT WK_TMP.婇嬈CD
     , WK_TMP.揦曑CD
     , M_晹栧.晹栧CD
     , WK_TMP.婇嬈怘嵽CD
     , WK_TMP.扨壙
  FROM (SELECT G_嵼屔F.婇嬈CD
             , G_嵼屔F.揦曑CD
             , G_嵼屔F.婇嬈怘嵽CD
             , ROUND(CASE WHEN (    SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔嬥妟 + G_嵼屔F.梻寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔嬥妟 + G_嵼屔F.梻寧惗嶻擖屔嬥妟) > 0
                                AND SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔悢   + G_嵼屔F.梻寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔悢   + G_嵼屔F.梻寧惗嶻擖屔悢) > 0
                               )
                          THEN --仴仴仴 暘巕乮嬥妟乯 仴仴仴
                               (   --仱仱仱 摉寧枛扞壍嬥妟 仱仱仱
                                   ROUND(CASE WHEN (    SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟) > 0
                                                    AND SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢) > 0
                                                   )
                                              THEN   SUM(CASE WHEN G_嵼屔F.慜寧枛扞壍嬥妟 > 0 THEN G_嵼屔F.慜寧枛扞壍嬥妟 ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟)
                                                   / SUM(CASE WHEN G_嵼屔F.慜寧枛扞壍悢   > 0 THEN G_嵼屔F.慜寧枛扞壍悢   ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢)
                                              ELSE CASE WHEN MAX(CASE WHEN G_嵼屔F.慜寧枛扞壍悢 > 0 THEN G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙 ELSE 0 END) = MIN(CASE WHEN G_嵼屔F.慜寧枛扞壍悢 > 0 THEN G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙 ELSE 99999999 END)
                                                        THEN MAX(CASE WHEN G_嵼屔F.慜寧枛扞壍悢 > 0 THEN G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙 ELSE 0 END)
                                                        WHEN SUM(G_嵼屔F.慜寧枛扞壍悢) > 0 AND SUM(G_嵼屔F.慜寧枛扞壍嬥妟) >= 0
                                                        THEN SUM(G_嵼屔F.慜寧枛扞壍嬥妟) / SUM(G_嵼屔F.慜寧枛扞壍悢)
                                                        ELSE MAX(G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙)
                                                    END 
                                          END 
                                          *
                                          (CASE WHEN SUM(G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢)) > 0
                                                THEN SUM(G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢))
                                                ELSE 0
                                            END 
                                           + SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔悢   + G_嵼屔F.梻寧杮晹堏摦擖屔悢 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔悢 + G_嵼屔F.梻寧惗嶻擖屔悢)
                                           )
                                         , 0)
                                   +
                                   --仱仱仱 梻寧擖屔悢 仱仱仱
                                   SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔嬥妟 + G_嵼屔F.梻寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔嬥妟 + G_嵼屔F.梻寧惗嶻擖屔嬥妟)
                               )
                               /
                               --仴仴仴 暘曣乮悢検乯 仴仴仴
                               (   --仱仱仱 摉寧枛扞壍悢 仱仱仱
                                   (CASE WHEN SUM(G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢)) > 0
                                         THEN SUM(G_嵼屔F.慜寧枛扞壍悢 + (摉寧巇擖擖屔悢 + 摉寧杮晹堏摦擖屔悢 + 摉寧堏摦擖屔悢 + 摉寧惗嶻擖屔悢) - (摉寧堏摦弌屔悢 + 摉寧攧忋弌屔悢 + 摉寧擖椡弌屔悢 + 摉寧移攑婞悢 + 摉寧怘嵽攑婞悢 + 摉寧扞壍弌屔悢 + 摉寧惗嶻弌屔悢))
                                         ELSE 0
                                     END)
                                   +
                                   --仱仱仱 梻寧枛扞壍悢 仱仱仱
                                   SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.梻寧堏摦擖屔悢   + G_嵼屔F.梻寧杮晹堏摦擖屔悢 ELSE 0 END + G_嵼屔F.梻寧巇擖擖屔悢 + G_嵼屔F.梻寧惗嶻擖屔悢)
                                )
                          ELSE CASE WHEN (    SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟) > 0
                                          AND SUM(CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢) > 0
                                         )
                                    THEN   SUM(CASE WHEN G_嵼屔F.慜寧枛扞壍嬥妟 > 0 THEN G_嵼屔F.慜寧枛扞壍嬥妟 ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔嬥妟 + G_嵼屔F.摉寧杮晹堏摦擖屔嬥妟 ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔嬥妟 + G_嵼屔F.摉寧惗嶻擖屔嬥妟)
                                         / SUM(CASE WHEN G_嵼屔F.慜寧枛扞壍悢   > 0 THEN G_嵼屔F.慜寧枛扞壍悢   ELSE 0 END + CASE WHEN M_揦曑.揦曑嬫暘 <> 2 THEN G_嵼屔F.摉寧堏摦擖屔悢   + G_嵼屔F.摉寧杮晹堏摦擖屔悢   ELSE 0 END + G_嵼屔F.摉寧巇擖擖屔悢   + G_嵼屔F.摉寧惗嶻擖屔悢)
                                    ELSE CASE WHEN MAX(CASE WHEN G_嵼屔F.慜寧枛扞壍悢 > 0 THEN G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙 ELSE 0 END) = MIN(CASE WHEN G_嵼屔F.慜寧枛扞壍悢 > 0 THEN G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙 ELSE 99999999 END)
                                              THEN MAX(CASE WHEN G_嵼屔F.慜寧枛扞壍悢 > 0 THEN G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙 ELSE 0 END)
                                              WHEN SUM(G_嵼屔F.慜寧枛扞壍悢) > 0 AND SUM(G_嵼屔F.慜寧枛扞壍嬥妟) >= 0
                                              THEN SUM(G_嵼屔F.慜寧枛扞壍嬥妟) / SUM(G_嵼屔F.慜寧枛扞壍悢)
                                              ELSE MAX(G_嵼屔F.慜寧枛寧暿憤暯嬒扨壙)
                                          END 
                                END 
                      END 
                     , 2) AS 扨壙
          FROM G_嵼屔F
          LEFT JOIN
               M_揦曑
            ON M_揦曑.婇嬈CD = G_嵼屔F.婇嬈CD
           AND M_揦曑.揦曑CD = G_嵼屔F.揦曑CD
          LEFT JOIN
               M_嵼屔狠嫩百
            ON M_嵼屔狠嫩百.婇嬈CD = G_嵼屔F.婇嬈CD
         WHERE M_嵼屔狠嫩百.扨壙寁嶼嬫暘 = 1
           AND M_嵼屔狠嫩百.扨壙寁嶼嬫暘2 = 1
         GROUP BY 
               G_嵼屔F.婇嬈CD
             , G_嵼屔F.揦曑CD
             , G_嵼屔F.婇嬈怘嵽CD
       ) WK_TMP
  LEFT JOIN
       (SELECT 婇嬈CD, 揦曑CD, 晹栧CD
          FROM M_晹栧
         UNION
        SELECT 婇嬈CD, 揦曑CD, 0 AS 晹栧CD
          FROM M_揦曑
       ) M_晹栧
    ON M_晹栧.婇嬈CD = WK_TMP.婇嬈CD
   AND M_晹栧.揦曑CD = WK_TMP.揦曑CD
--仴仴仴仴扨壙寁嶼嬫暘亖2:儅僗僞仴仴仴仴
--庢摼偟側偄


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

