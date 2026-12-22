// Draws the Moon's near side out of the hex bytes that spell FULLMOON (46 55 4C 4C 4D 4F 4F 4E).
// Brightness per cell, row by row, sampled from NASA's CGI Moon Kit (LRO camera data, public domain).
const MOON_ROWS = [
  "75544233345532",
  "135776677889886430320123",
  "1564315555679+9+663110zxy11224",
  "46+79310142556457+8530z1zyy2yzz056//",
  "24945zzwuvwwxtqtsxy30wzvuxvttwvtsy229///",
  "22541wtumnkonmjhennqpqrrvtstvpnmst2y15///95/",
  "wzwzxttoomiicaZZcdaZcXVZfkqlkilnlporsutz5//542z/",
  "nqvysrongfgjldecYZWZYccVWbcaehgedeebdcdejkq48863wyxh",
  "ibkrmifdYXYYfnfhhfbXfomkkiigdbbgfccbXcYXWWYimw016yyr0m",
  "laWjiecVdlfiommkhjclp2odfhhmzlZgedbbabbXaYWXWYhksrv0mwyzv1",
  "lZXUXPNPYgmnspklkngiZahnQIfmnvuonjeocamkhebYZaYhosxuttyxt0u0",
  "eUUYXTNOTZptosiggmcWQNPVXedholpwmoocbdftujgcgdmbepqstrtqpnt0su",
  "iPRSTUQYaktsoneZahaRSTRNdXSPSXnuqmqoeehgjgigmjjebjqnotqvwodoqvqu",
  "ONNPSSbTjlhmpXOPPMNFHLNLSTQcRRUSbkjlolelkjnlsjecgbhkjqpovs4olgrxws",
  "OHLLNPMKXhhifjOKORNJEFHNPMOPPOPRTbpinnllfntvqmledeeiggeilmpwojhgseut",
  "VNILLNKJHXcdbhXLIILHFEFHMLNOQQMQRTVdngoqmpoppilihhbirlkmihglmsmopikqv4",
  "hNHIIMLMHVbbbeeTKFDEGHFHJIMNPKMONUUcYdjmmpoqlkmijWbaekbgehemnpvpgvrnns31",
  "ZMGIGMIKJHXZabVKJHEFEDEGIHHMNRMMOTTYgcdekerqughokgeVVVYZfcYfjonrrknsoupn0x",
  "dKHHKMOHMMRVSVeMHLJKFDDEHHJHLOPNNOSXacacbfdooseXfiijVQWYYcdUSfpqjmopssyqoqsv",
  "eIHGKLIIKNJQUWUQHHHIHFHFDIKHIKNOLLRSSYWWUWbillgRIKNXaceUTSYUUPaprlrsrrtwtqmkrz",
  "SFGIMJIGKLJNLOMHHJMNJJIGGFJJKLLOKFLYPXYjYTYZqpQIMLLOVaWPLNXZVQZcgtwpqlsw1omnox",
  "SDNKLGGGIMKKJKMJGKMNKHHIDHFFLIHIJMFHOPVYghVSWbfMLONMLOLMTLPYmdUYdfowsttoo3yqokpx",
  "bCKRDFHHKMMLLJKMHJLRJHHHHEFEGIKKLMJIIKPTXccYYYhZJGIJKLIIOOJKdloZgorsvqysruvwnkpyxv",
  "MHGDEFLLLLOPLNPQKLKLJIHGHHIHKJJJKKJNLWVZbeedWUTOOFFNKGHJOLKGTjqklnrsuvv2ottxqlisvx",
  "SPQHGEEJNHSQPLLIJLOQJJLHLHLHGPJIJMJHKSUVYacdeUTMKMILGHIJJPMKEFMbgmsstt2vzwtt1pmmtwzx",
  "URMGDDGKFPTPOLLJMRRPGGLOKLIFFLJJORMNVeUWSWZfceXQHMOLHILHLKMHECDSimvrrswtu9vtqlsttpuz",
  "TLSHEHGFELZaPPVNKKOKLIEJNJJHGJLJPcWMWcceaZUPNUlWPHHKIHHLIMKKHHCCGVmuzvqupqwqpognrkqpx5",
  "NUGDCEDHIQeXSTSJLIIFKJGIMHIKIEQGJNOJPbacdaVMMZcbTEFFGHHIIOMHHJIDMYjvzwusqqllnoohjjplvy",
  "YRVGEGCFHMd2UURRJJGHHHKJGLNMMKJNIINLMISacZacSfjlXPEDCAFIGKNIGEIIBHXaqsqtrpkfjflrfhZljty2",
  "SUIGKDDIISfgWSMKFFIHLJcMHOQLJTLMJJJLGFKMSRciqofdXGBCCCFFFQMHDDGJEHPeikekqpbjjkejfUOeWht0",
  "lWHLSCABFLQPQQQMLLMNKNUUSQLILQOJQILLNJJJHKOckkrdWSIAAFFIFGQLIFFGIGBKbffZUpujqlolUSRRMVXjut",
  "eOFNGBBEGJJOMOROHMLKKOXROKSKLSOKOLNOLMPHGIVkihjbZQNLADGEDHOMGGGIHEBPbgdbTjxntnoqQRRQPLVhqt",
  "cIDGBAADFIIJIJMTNLGIJMNPMSQPKMQQVMPNQUIJMYbafeUYLNHLKJLDCIHKGFFGECGSZYSTSTaqusvrYRMLJGGYnq",
  "qXGGFAABGDFFGIIPSLMHHJOOPRYXPOPNRTTQQTQKYadciXcRTVQQGJNRQIIGHHCCAFJEFRRUMNHQft60yhNNKJEFPqoh",
  "nSIFAAABDDFGIILNSWNEFLPUabacUWVTWbWWVVZZcZZYcVSPKOLPLLPJNbrUKPLBDCHGAGKQLKEVhio//tVNJIEFGmmd",
  "lODFFCBAACCHGIIOQaOIQUShfdZgfbfaabcecTNMJXVUYQJKKIHIXqYIKIdcVPKCOAACABCHFFEGalfr3lSMJIFGMgmi",
  "udTFDFBAAAAAIJGIQQWPFMQMagbXckkhecbeeVXQPNPKNOOKOMGIILgbJKVNUSEAAAAACCBAAEEAAbgjj6pYNJIGDgfscW",
  "ofSHFFCAAADBFMGMPPRaOIKWfgohefmlifcbcaVTPJIAAEMHHGHDBHQQMPVbQCBAAAAABCGEAAAAAGaeiv0iUIIGGkcqgV",
  "pkTPCFBABCCBFCHKPZUZSHLSfeqifisthddceYSQRMIAAIOJGCEAABMENQVgLEAADAAEHFBAAAAAAAAKefuogNHIHljkjd",
  "rjbJDCBBAAADCBDMPdcZRJNSdhghjy13idcbaaXSKKFCFMSWRKFDAAHMSZeYVFAAAAAFKEAAAAAADHBJQcuqphQWegmloo",
  "trhODDDDDBECBBLSchggUTPSVZghlv0vhfbacWSNINOMZXbcZVKPKKMTfffVUGAAAAAAABABAAAAFDEaaXpsnkljjigZrl",
  "p8tjRCFQCGEDDACKQfpnhXROSNTZfcdhfYZUNTWUJDHMRaZYfgZUaRTSSfgjeVFAAABHDAAAAABAABDUWSMThopkiiacVeld",
  "w0rkREDGEDEEEGIMPcglfWWUVdXeiaeZXXSLRSQMAACHXkobgddfcWSdehondXOCDKFHAAACCAABDBHHLRXPVhlnnnaRQWul",
  "uvnsdICEAEECDEFKPTZhYOQTZacbfdbaUVPDHIQOAAGLSceYgVgqlbjnmojjfYNFFHGCABABECEEKGHGOWbXOQimlomTVjts",
  "vsqveLAAAAECLCBEORObQMSYQQVafgeWWULIONRLABHLNVVcjglrjgpuytojcZQKFDCBAEBBGECMFEJMQRVRIDUegiiZdqod",
  "qou1eLAAAAGCEAEAQQLZJMWROOSbZXheTXLLPOMMMEKHGQRWYeinmlpw1xrieagTEDBDFCBEIIGIEDFMUSOHECCTcefUccld",
  "pursaJBAAAFEDBCBISNSMPOQSRTYXYicdXQJKPTKNLOLJSOQVZkoptrx51uokgbVMDCGJDEHJKWQHDGOVPOIHBAEHSbQiZee",
  "qsqqWFEBCBECDGFDEFHMNNIRRSTRRYYVmeUNMMKOOPXXVRMOUegprtvvzvqrpjhTRHHEHFFFGXniVRMUPGJHIOABESRMbieW",
  "quuuVOFECADBBCABBEFGJLHJKQVSPTaOZdXQNMQSRYkgdSOOYhnropssvvoqtnkdicPMGIGGOrtphgdcLKFJEHAFHQWUZdgT",
  "rhsqeOCBAABDADBAGFDFHNMULRNSMMPKSWZUYUSSbaZheleZdfjnotuoonrpurqrqnjjVNJHblighkdVHLKNDFFFLKacdfmW",
  "oeuhqbCAAAPGADACKIBCGLMbGYRMIJMKSYZWWXYdmkhxlgghgilnr0tmoqrqpqtt7yqscRLLimhflhdXIJJKGFHIQNVmigmV",
  "vkrTrYHAAAEICCDBEECCGJKNIMKJLISTYZagRVbpxpirkljjllmmtqrnuosqrtx22yujZTQWelkggghgNJKIIGHMRSWhZjla",
  "sonHegRJAACLCLBFAGKDIOJMUTXNPKQUXcXaMQQdouokortomljooqvrrosntu4/5ulYQQWYfojkkhaTVKHJHGKOSMXdbcif",
  "uprDtrSJDAAMBCBCCFJFGMKOZeXLIJRNYZaaSPNcfmjmpoqnjokour1zustspy9/2vjfUZWVikjqtleTPIIJJHKLReegehid",
  "vvmbrnZSFBAAGEEFCELCGJUQhfSFGJOPUYjeNGLRXgijmhjjhspnuv82vtxsptyz0nifZaUcikin2trfOQHKFIMRbzsmflim",
  "spopoeXJJDCFLCDFFLEFHIQZiMGFKKLIXghOGKLRbkoldehhknlputsplrpvvuv4yqjlhacdlmqrrwZabOJIJSXm0tmllp",
  "qoplojeNFKNDHHAGKJEDIKJSZJHEJIJJQRcbKHJUagsodddjkhgnpqqosvu111z7zyyxqeiccajgputfbTOLQWYnwnmlqo",
  "pnqssniRFRUFNGHHWJCCGHHPODJEGILINQgfRUMRdhjknkjimjgktnnnqou42x20v025ogwkaQVhnqucOURNSSXfnllkmu",
  "qorqopsgMUYMPRWNXeGLFEFJNFJGHKMKMPUmNILQegblphnglkjoqiortuu3sswx15z0stmgbRTVYuskaiVXYTZZgmljjn",
  "opymkm5hbcULSXVVbfTHIGFGHMTWgONQWMNXOFLWQOVgkfmikoslkmrnnnovvpsy6/10umeaSPVahulsjmhdYSZkgjhint",
  "rqotjljdhPQZVcYehZQYEDAFSVamLMRSNOQNGNcUdajpimjjglkmosrqquqqnvx47470laUSUYZspwpbknoVSdhdifml",
  "ronepknehWRWXbfcaVIVATQFTZZiMPMNMLQOKGJORfjnmqkmmonttx4vwnnnsvwz0//wlZVURVTtqcgohabVXfVZidqr",
  "rpmirvlfjZZdeddiddFRPJKMJcbXPMLUNNNOQJGOjgirrpkp00pnppumrnlostsuz6/yjbXTZPQspYmifZYbVgYbeiqx",
  "qnswuplgdfemmqVYWEHDKZUbadOMNNQNNHBKPKWoqjotrkjpovphmonpnqrtppwuz4vpecPTNOmlehnTUXkkkfhfn0",
  "ys0wvwridghlvZMEABAKYebOdZWmaNOLIFONMHVmnrprjglomtigmoqnprrrqqytvtxuudiTeXcimYhdUXzvpdgips",
  "tr3y10qjgjimhZHGCHHGPibSZXXbeQNNIGJKGKWfkyqnjjnmnpjkrpsqvtsslrwsuvu1jbkktndmpbidXgvsljjlst",
  "1rv/+2xqkkmhPIFDCCCIZRPROXQXQLLaMHKHPZakstomsrpommmpquxyvommmrvy83qmmpvrbeokqophqtwjkjnn",
  "ztq9/8ytxnlwhNINEDCCPVQPLdXSPLIIJFHHKRUdprkqryxkpozsvtxwsojnrt553sontonontrqyoumrruqlnnq",
  "sp1//1zrrlnjVQMGGFEIKWVOObSRLJGFJHKKQXjsokr15rpou00z0uurmkqvz830wttwqpjsutxvywrsxxruiq",
  "yvu171woxyoiSOMKHHIXTUiNNTZSOGIHKGKKSVmqwry34vptz832unmrptsx24vw0z1ttnosuwuy00u0vyuslw",
  "xsnuvtt23skhTYDLMJUfeZWONeTVMOSVTcXZfx00172253tw0ztxnoqrz3zstvty2uroqpspv33450z1vxlq",
  "zrsqqwopvyymrbUPXSdkgRPVcdnWWbYWTknrt360x254344yyvqnowsz2wpvxsvwvrptqstsu65/813x1ojt",
  "soopsvpu15vtdfXgbehaNeiihu0tjkiZowy064014456zzxxpqqnsv2wxtuyuqqqmx2yvvvx6/7/+v1ymn",
  "ysotpoqrv19nhkdaalcRLSTUXjywyruow299+9//+05673xywqvsx93tv30xvopqovxvqpt0//6/210suq",
  "xnusskikopmkbklikqVTaaUepz/2urzv61/////747/44wvxx3y8xswtqrtsqtpqsvuwtz5++//y1rqm",
  "oyopqtunpllYacfgjicdfnlrqp30604///9//743227ww10xzwrttqzvtqqspmsytutz38989wrssq",
  "usnkf0qoqwohXblkakppgnruvwv3054////////76050y/0zrqrxpprononssvuvusppy53zpwrqvh",
  "rsrowwnkelkgdjrqpronprzsrx3479//////+99552y2xzsrzzuurtqwsyursutrwrw40zzprsnf",
  "qupurshljmqlommqqmgjhovx1798//9+//9//9/+630vsxuvy1zx25xtutuurwt0x0vpstoqrX",
  "otvtvgelmpvmurvxvu1opv3167+6575////9641154yy076vv12wqqouwyz3y1vywmonmjkf",
  "trqtoSZnihfnruttoytvuv02971//77//85996775ywx55rx12sqqqwyy4z230tjpplijh",
  "rrpslgjlkhgpqqxrpsn1u40694//948//8874/45txsvqpxtrrsuxxsx160xysnkkrjW",
  "stppnnaogflkmrwryqty005/67558+//9//405xsooruqtutv147zy2982xrnnrnrf",
  "ruqqslsgefniqszrrxvxyy/99/////+/94423z0wuruoqpqwxvy1373uponturif",
  "t0pnmjkhdhjnmxssqvyw379/+//9///9+/607910yywwttyutrw0wsunwu2oeZ",
  "rxontunjdklootsptz0734//+70571y/76y2vuyrryvvxwwywzyuopyymgia",
  "vvoorqogdkrsrqsrv3612////69892/51zyxvv1yxvxwy2z1wwqqoqlhUh",
  "suquutpjlsptrwx70v69/752560y1210zvux01y0tu0zwrt1nqoqkY",
  "qtuvy0wos0vrsw3xw49/388/4404341xx2y0vwwvxxutvvvwy0pj",
  "w1x12344yuu52z446/+//53zy46z73252y4uv1wwvxwyzwy0",
  "3488615231y5337////402153143yxz31zxx02202w1x",
  "065463511047//////89674276001231025//624",
  "468+84511557/++9865524/5664354667520",
  "266433401356655245654635553210",
  "3443334557768+999+665342",
  "21214466676593",
];
const MOON_HEX = '46554C4C4D4F4F4E';
const MOON_LEVELS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

function drawMoon(canvas, animate) {
  const g = canvas.getContext('2d'), n = MOON_ROWS.length;
  const dark = [38, 38, 58], mid = [135, 135, 175], lit = [255, 255, 255];
  const blend = (a, b, t) => a.map((v, k) => Math.round(v + (b[k] - v) * t));
  const tone = v => `rgb(${v < .5 ? blend(dark, mid, v * 2) : blend(mid, lit, v * 2 - 1)})`;
  const cells = [];
  MOON_ROWS.forEach((row, j) => {
    const start = (n - row.length) / 2, y = (j + .5) / n * 2 - 1, half = Math.sqrt(1 - y * y);
    [...row].forEach((ch, k) => {
      const i = start + k, x = (i + .5) / n * 2 - 1, r2 = x * x + y * y;
      const v = (.1 + .9 * MOON_LEVELS.indexOf(ch) / 63) * (1 - .3 * r2 ** 4);
      // phase at which this cell lights up: 0 on the right limb, 1 on the left
      cells.push({ i, j, v, h: MOON_HEX[(j * n + i) % 16], at: (1 - x / half) / 2 });
    });
  });
  cells.sort((a, b) => a.at - b.at);
  let size = 0, phase = animate ? .22 : 1, done = 0;
  const cell = (c, on) => {
    const s = size / n, x = Math.round(c.i * s), y = Math.round(c.j * s);
    const w = Math.round((c.i + 1) * s) - x, h = Math.round((c.j + 1) * s) - y;
    g.clearRect(x, y, w, h);
    g.fillStyle = on ? tone(c.v) : '#1d1d2b';
    if (on) { g.globalAlpha = .1 + .62 * c.v * c.v; g.fillRect(x, y, w, h); g.globalAlpha = 1; }
    g.fillText(c.h, x + s / 2, y + s / 2);
  };
  const paint = () => { while (done < cells.length && cells[done].at <= phase) cell(cells[done++], true); };
  const reset = () => {
    size = canvas.width;
    g.clearRect(0, 0, size, size);
    g.font = `600 ${size / n * 1.3}px "JetBrains Mono", ui-monospace, Menlo, monospace`;
    g.textAlign = 'center'; g.textBaseline = 'middle';
    done = 0;
    if (phase < 1) for (const c of cells) cell(c, false);
    paint();
  };
  const fit = () => {
    const w = Math.round(canvas.clientWidth * Math.min(2, devicePixelRatio || 1));
    if (w && w !== canvas.width) { canvas.width = canvas.height = w; reset(); }
  };
  fit();
  new ResizeObserver(fit).observe(canvas);
  document.fonts?.load('600 12px "JetBrains Mono"').then(reset, () => {});
  if (animate) {
    const t0 = performance.now();
    const step = now => {
      const t = Math.min(1, (now - t0) / 1800);
      phase = Math.max(phase, .22 + .78 * (1 - (1 - t) ** 4));
      if (t === 1) phase = 1;
      paint();
      if (t < 1) requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
    setTimeout(() => { phase = 1; paint(); }, 2400); // end full even if frames were throttled
  }
}
