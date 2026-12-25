#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
// gor n_tri < float tri[9n] > uint8 gorunur[n]
#define S 900
static float z[S*S]; static int id[S*S];
int main(int c,char**v){int n=atoi(v[1]);float*T=malloc(36L*n);if(fread(T,36,n,stdin)!=n)return 1;long*say=calloc(n,sizeof(long));
 float cx=0,cy=0,cz=0,r=0;float mn[3]={1e9,1e9,1e9},mx[3]={-1e9,-1e9,-1e9};for(int i=0;i<n*3;i++)for(int k=0;k<3;k++){float q=T[i*3+k];if(q<mn[k])mn[k]=q;if(q>mx[k])mx[k]=q;}
 cx=(mn[0]+mx[0])/2;cy=(mn[1]+mx[1])/2;cz=(mn[2]+mx[2])/2;for(int k=0;k<3;k++)r+=(mx[k]-mn[k])*(mx[k]-mn[k]);r=sqrtf(r)/2*1.01;float ol=S/2/r;
 float P[]={12,25,35,45,52,60,70,82};
 for(int a=0;a<48;a++)for(int p=0;p<8;p++){float ya=a*2*M_PI/48+.03,pi=P[p]*M_PI/180,cyw=cosf(ya),syw=sinf(ya),cp=cosf(pi),sp=sinf(pi);
  for(int i=0;i<S*S;i++){z[i]=-1e9;id[i]=-1;}
  for(int t=0;t<n;t++){float X[3],Y[3],Z[3];for(int k=0;k<3;k++){float x=T[t*9+k*3]-cx,y=T[t*9+k*3+1]-cy,w=T[t*9+k*3+2]-cz;float x2=x*cyw+w*syw,z2=-x*syw+w*cyw;X[k]=S/2+x2*ol;Y[k]=S/2+(y*cp-z2*sp)*ol;Z[k]=y*sp+z2*cp;}
   float A=(X[1]-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(Y[1]-Y[0]);if(A<=1e-6)continue;
   int x0=fmaxf(0,floorf(fminf(X[0],fminf(X[1],X[2])))),x1=fminf(S-1,ceilf(fmaxf(X[0],fmaxf(X[1],X[2])))),y0=fmaxf(0,floorf(fminf(Y[0],fminf(Y[1],Y[2])))),y1=fminf(S-1,ceilf(fmaxf(Y[0],fmaxf(Y[1],Y[2]))));
   for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float px=x+.5,py=y+.5;float a0=((X[1]-px)*(Y[2]-py)-(X[2]-px)*(Y[1]-py))/A,a1=((X[2]-px)*(Y[0]-py)-(X[0]-px)*(Y[2]-py))/A,a2=1-a0-a1;if(a0<-1e-5||a1<-1e-5||a2<-1e-5)continue;float d=a0*Z[0]+a1*Z[1]+a2*Z[2];if(d>z[y*S+x]){z[y*S+x]=d;id[y*S+x]=t;}}}
  for(int i=0;i<S*S;i++)if(id[i]>=0)say[id[i]]++;}
 fwrite(say,sizeof(long),n,stdout);return 0;}
