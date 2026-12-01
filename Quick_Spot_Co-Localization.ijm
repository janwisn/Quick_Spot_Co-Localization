res=getDir("Specify results folder");

srtchk=getBoolean("Are images already sorted into cell phase subfolders in " + res + "?");

if(srtchk==0) {ind=getBoolean("Will you choose individual cell(s) in a larger image?");
if(ind==0) {src=getDir("Select folder containing subfolders with cell phase names");
lst=getFileList(src);

setBatchMode(true);
for (j = 0; j <5; j++) {if(j==0) {ccph="Prophase"; 		}
if(j==1) {ccph="Anaphase"; 		}
if(j==2) {ccph="Metaphase"; 		}
if(j==3) {ccph="Telophase"; 		}
if(j==4) {ccph="Interphase"; 		}

myDir0=src + ccph + File.separator;
lst0=getFileList(myDir0);

myDir1=res + ccph + File.separator;
File.makeDirectory(myDir1);

for (i = 0; i < lst0.length; i++) {if(endsWith(lst0[i], "AuroraB.tif")==1) {open(myDir0 + lst0[i]);	
ttx=File.nameWithoutExtension;


myDir2=myDir1 + ttx + File.separator;
File.makeDirectory(myDir2);

run("16-bit");
rename("A");
saveAs("Tif", myDir2 + "A");
close(); 

brd=substring(lst0[i], 0, indexOf(lst0[i], "_Aur")) + "_BRD4.tif";
if(File.exists(myDir0 + brd)==1) {open(myDir0 + brd);
run("16-bit");
rename("B");
saveAs("Tif", myDir2 + "B");
close();   }

dap=substring(lst0[i], 0, indexOf(lst0[i], "_Aur")) + "_DAPI.tif";
if(File.exists(myDir0 + dap)==1) {open(myDir0 + dap);
run("16-bit");
rename("D");
saveAs("Tif", myDir2 + "D");
close();		}		}		}		}
setBatchMode(false);		}

else {imtp=getBoolean("Choose image type:", "original", "RGB");
if(imtp==0) {src=getDir("Select folder RGB_SETS");		}
else {src=getDir("Select folder folder containing original images");	}

lst=getFileList(src);
	
for (i = 0; i < lst.length; i++) {open(src + lst[i]);
ttx=File.nameWithoutExtension;
if(imtp==1) {rename("x");
run("Split Channels");
run("Merge Channels...", "c1=C1-x c2=C2-x c3=C3-x create");
rename(ttx);		}

setTool("rectangle");

for (j = 0; j < 10; j++) {Dialog.createNonBlocking(" ");
Dialog.addMessage("Draw a rectangle around cell of interest", 20, "Red");
Dialog.addChoice("Cell is in ", newArray("Interphase", "Prophase", "Anaphase", "Metaphase", "Telophase"), "Metaphase");
Dialog.addToSameRow();
Dialog.addCheckbox("this is the last cell to be selected", true);
Dialog.show();
ccph=Dialog.getChoice();
lastc=Dialog.getCheckbox();

myDir1=res + ccph + File.separator;
chkdir=File.exists(myDir1);
if(chkdir==0) {File.makeDirectory(myDir1);		}

myDir2=myDir1 + ttx + "_" + j+1 + File.separator;
File.makeDirectory(myDir2);

run("Duplicate...", "title=X duplicate");
if(imtp==0) {setSlice(2);		}
else {setSlice(1);		}
run("Duplicate...", "title=A");
if(imtp==0) {run("16-bit");		}
saveAs("Tif", myDir2 + "A");
close();
if(imtp==0) {setSlice(3);		}
else {setSlice(2);		}
run("Duplicate...", "title=B");
if(imtp==0) {run("16-bit");		}
saveAs("Tif", myDir2 + "B");
close();
if(imtp==0) {setSlice(4);		}
else {setSlice(3);		}
run("Duplicate...", "title=D");
if(imtp==0) {run("16-bit");		}
saveAs("Tif", myDir2 + "D");
close();
close("X");
if(lastc==1) {j=10;		}		}	
close();		}		}		}

		

//create custom table
title1 = "Colocalization Results"; 
title2 = "["+title1+"]"; 
f=title2; 
run("New... ", "name="+title2+" type=Table"); 
print(f,"\\Headings:Phase\tImage\tAurora_B spots\tBRD4 spots\tColocalized spots");

sptchk=0;
for (i = 0; i < 5; i++) {if(i==0) {ccph="Prophase"; 		}
if(i==1) {ccph="Anaphase"; 		}
if(i==2) {ccph="Metaphase"; 		}
if(i==3) {ccph="Telophase"; 		}
if(i==4) {ccph="Interphase"; 		}

myDir1=res + ccph + File.separator;
chkph=File.exists(myDir1);
if(chkph==1) {lstRS=getFileList(myDir1);
for (j = 0; j < lstRS.length; j++) {open(myDir1 + lstRS[j] + "D.tif");
run("Gaussian Blur...", "sigma=2");
resetMinAndMax;
run("Enhance Contrast", "saturated=0.35");
if(sptchk==0) {getPixelSize(unit, pixelWidth, pixelHeight);
tol=round(0.625/pixelWidth);		}

setAutoThreshold("Default dark 16-bit no-reset");
setOption("BlackBackground", true);
run("Convert to Mask");

run("Fill Holes");	
setTool("Wand");
waitForUser("Click on the nucleus / chromosomes to analyze (hold SHIFT if >1)\nYou can also edit nucleus outline etc.");
run("Clear Outside");
run("Select None");
run("Restore Selection");

open(myDir1 + lstRS[j] + "A.tif");
run("Median...", "radius=1");
resetMinAndMax;
run("Enhance Contrast", "saturated=0.35");
if(sptchk==0) {run("Find Maxima...", "prominence=10 output=[Single Points]");
close();
waitForUser("In the next window activate preview and adjust prominence value to select foci -\nthen enter that number in the following Dialog box!");
run("Find Maxima...");
close();
Dialog.create("");
Dialog.addNumber("Enter prominence value for Aurora B:", 10);
Dialog.show();
promA=Dialog.getNumber();		}
run("Find Maxima...", "prominence=promA output=[Single Points]");	

open(myDir1 + lstRS[j] + "B.tif");
run("Median...", "radius=1");
resetMinAndMax;
run("Enhance Contrast", "saturated=0.35");
if(sptchk==0) {run("Find Maxima...", "prominence=20 output=[Single Points]");
close();
waitForUser("In the next window activate preview and adjust prominence value to select foci -\nthen enter that number in the following Dialog box!");
run("Find Maxima...");
close();
Dialog.create("");
Dialog.addNumber("Enter prominence value for BRD4:", 20);
Dialog.show();
promB=Dialog.getNumber();
sptchk=1;		}
run("Find Maxima...", "prominence=promB output=[Single Points]");	

selectImage("D.tif");
run("Select None");
run("Restore Selection");

selectImage("A.tif Maxima");
run("Restore Selection");
run("Clear Outside");
run("Select None");
sptsA=getValue("RawIntDen")/255;
run("Green");
run("Scale...", "x=5 y=5 interpolation=None average create");
run("Maximum...", "radius=tol");
setOption("BlackBackground", true);
run("Convert to Mask");
close("A.tif Maxima");
close("A.tif");

selectImage("B.tif Maxima");
run("Restore Selection");
run("Clear Outside");
run("Select None");
sptsB=getValue("RawIntDen")/255;
run("Red");
run("Scale...", "x=5 y=5 interpolation=None average create");
run("Maximum...", "radius=tol");
setOption("BlackBackground", true);
run("Convert to Mask");
close("B.tif Maxima");
close("B.tif");
close("D.tif");

if(sptsA * sptsB ==0) {colAB=0;		}
else {imageCalculator("AND create", "A.tif Maxima-1","B.tif Maxima-1");
run("Ultimate Points");
run("Multiply...", "value=255");
colAB=getValue("RawIntDen")/255;		}

if(j==0) {print(f,ccph + "\t" + lstRS[j] + "\t" + sptsA + "\t" + sptsB + "\t" + colAB);		}
else {print(f," " + "\t" + lstRS[j] + "\t" + sptsA + "\t" + sptsB + "\t" + colAB);		}

nim=nImages;
for (u = 0; u < nim; u++) {close();		}		}		}			}	

selectWindow("Colocalization Results");
saveAs("Text", res + "Colocalization.csv");
close("Colocalization Results");
exit("FINISHED");






